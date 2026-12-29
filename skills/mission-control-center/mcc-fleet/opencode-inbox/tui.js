// Delivers messages from other agents to the session this pane shows, without
// touching the prompt a person may be typing in. scripts/lib.lua writes them.
//
// /tmp/rex-fleet/inbox/<block>/ holds:
//   alive        epoch seconds, renewed while this TUI shows a session
//   <id>.msg     waiting; the sender may still withdraw it
//   <id>.taken   being handed to OpenCode
//   <id>.queued  OpenCode stored it; it runs when the current step ends
//   <id>.seen    it is in the conversation
import { chmodSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync, writeFileSync } from "node:fs"
import { join } from "node:path"

const ROOT = "/tmp/rex-fleet/inbox"

export default {
  id: "rex-fleet-inbox",
  setup(api) {
    const block = process.env.REX_BLOCK?.replace(/^block:/, "")
    if (!block) return
    const dir = join(ROOT, block)
    const move = (id, from, to) => renameSync(join(dir, `${id}.${from}`), join(dir, `${id}.${to}`))
    const waiting = new Map() // queued id -> session it went to
    let busy = false

    async function tick() {
      const route = api.ui.router.current()
      if (route?.type !== "session") return rmSync(join(dir, "alive"), { force: true })
      const sessionID = api.data.session.root(route.sessionID) || route.sessionID
      mkdirSync(dir, { recursive: true })
      chmodSync(dir, 0o700)
      writeFileSync(join(dir, "alive"), String(Math.floor(Date.now() / 1000)))
      for (const file of readdirSync(dir).sort()) {
        const [id, state] = file.split(".")
        if (state === "seen" && Date.now() - statSync(join(dir, file)).ctimeMs > 60_000) rmSync(join(dir, file)) // its sender left
        if (state === "queued" && !waiting.has(id)) waiting.set(id, sessionID) // left by a previous run
        if (state !== "msg" && state !== "taken") continue
        if (state === "msg") move(id, "msg", "taken")
        // The fixed ID makes a retry after a crash land on the same message.
        await api.client.session.prompt({
          sessionID, id: `msg_${id}`, text: readFileSync(join(dir, `${id}.taken`), "utf8"), delivery: "steer",
        })
        move(id, "taken", "queued")
        waiting.set(id, sessionID)
      }
      for (const [id, session] of waiting) {
        // A message shows on screen while it still waits in the session's inbox.
        if (api.data.session.pending.list(session).some((item) => item.id === `msg_${id}`)) continue
        if (!api.data.session.message.get(session, `msg_${id}`)) continue
        move(id, "queued", "seen")
        waiting.delete(id)
      }
    }

    const timer = setInterval(async () => {
      if (busy) return
      busy = true
      try { await tick() } catch {} finally { busy = false }
    }, 250)
    return () => {
      clearInterval(timer)
      rmSync(join(dir, "alive"), { force: true })
    }
  },
}
