import { test, expect } from 'bun:test'
import { mkdtempSync, rmSync } from 'fs'
import { tmpdir } from 'os'
import { join } from 'path'
import { createRouter } from './routing'

async function drain(router: ReturnType<typeof createRouter>, key: string, live: Set<string>) {
  const messages: any[] = []
  await router.deliver(key, live, async payload => { messages.push(payload) })
  return messages
}

test('a live topic receives its message', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'telegram-routing-'))
  try {
    const router = createRouter(dir, 'home')
    router.route('repo', { text: 'hello' }, new Set(['repo']))
    expect((await drain(router, 'repo', new Set(['repo'])))).toEqual([{ text: 'hello' }])
  } finally { rmSync(dir, { recursive: true, force: true }) }
})

test('unknown and General topics go home', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'telegram-routing-'))
  try {
    const router = createRouter(dir, 'home')
    router.route('absent', { text: 'unknown' }, new Set(['repo']))
    router.route(undefined, { text: 'general' }, new Set(['repo']))
    expect((await drain(router, 'home', new Set(['repo']))).map((p: any) => p.text).sort()).toEqual(['general', 'unknown'])
  } finally { rmSync(dir, { recursive: true, force: true }) }
})

test('home drains abandoned spools but leaves live sessions alone', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'telegram-routing-'))
  try {
    const router = createRouter(dir, 'home')
    router.spool('absent', { text: 'waiting' })
    router.spool('repo', { text: 'live' })
    expect((await drain(router, 'home', new Set(['home', 'repo'])))).toEqual([{ text: 'waiting' }])
    expect((await drain(router, 'repo', new Set(['home', 'repo'])))).toEqual([{ text: 'live' }])
  } finally { rmSync(dir, { recursive: true, force: true }) }
})

test('a spooled message is delivered only once', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'telegram-routing-'))
  try {
    const router = createRouter(dir, 'home')
    router.spool('repo', { text: 'once' })
    expect((await drain(router, 'repo', new Set(['repo'])))).toEqual([{ text: 'once' }])
    expect((await drain(router, 'repo', new Set(['repo'])))).toEqual([])
  } finally { rmSync(dir, { recursive: true, force: true }) }
})


test('failed admission retains a message and successful admission acknowledges it once', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'telegram-routing-'))
  try {
    const router = createRouter<{text: string}>(dir, 'home')
    router.spool('repo', {text: 'retry'})
    await expect(router.deliver('repo', new Set(['repo']), async () => { throw new Error('busy') })).rejects.toThrow('busy')
    const accepted: string[] = []
    await Promise.all([1, 2].map(() => router.deliver('repo', new Set(['repo']), async p => { await Bun.sleep(10); accepted.push(p.text) })))
    expect(accepted).toEqual(['retry'])
    await router.deliver('repo', new Set(['repo']), async p => { accepted.push(p.text) })
    expect(accepted).toEqual(['retry'])
  } finally { rmSync(dir, {recursive: true, force: true}) }
})
