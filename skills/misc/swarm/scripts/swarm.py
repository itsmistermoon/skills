#!/usr/bin/env python3
"""Casts web seekers over a list of angles, then synthesizes what they found.

  swarm.py cast <run folder> [--model gpt-6-luna] [--effort medium] [--parallel 10] [--timeout 600]
  swarm.py synthesize <run folder> [--model opus] [--effort xhigh] [--timeout 3600]

The run folder holds brief.md and angles.md (one angle per line).
"""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import tempfile
import time

REFERENCES = Path(__file__).resolve().parents[1] / "references"
CODEX_HOME = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex")
# Seekers read untrusted pages, so they get web search and nothing else.
DISABLED = ("shell_tool", "unified_exec", "apps", "plugins", "browser_use", "computer_use",
            "in_app_browser", "image_generation", "view_image")
READ_ONLY = "Read,Glob,Grep,WebFetch,WebSearch"


def run(cmd, timeout, **kwargs):
    """Runs cmd in its own process group, so a timeout also ends its children."""
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                         text=True, start_new_session=True, **{k: v for k, v in kwargs.items() if k != "input"})
    try:
        out, err = p.communicate(kwargs.get("input"), timeout=timeout)
        return p.returncode, out, err
    except BaseException as error:
        os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        if isinstance(error, subprocess.TimeoutExpired):
            return 124, "", f"timeout after {timeout} s"
        raise


def read_angles(text):
    lines = (re.sub(r"^\s*(?:[-*]|\d+[.)])\s+", "", line).strip() for line in text.splitlines())
    return [line for line in lines if line and not line.startswith("#")]


def seek(number, angle, brief, folder, home, args):
    target = folder / "findings" / f"{number:02}.md"
    prompt = f"{(REFERENCES / 'seeker.md').read_text()}\n# Problem\n\n{brief}\n\n# Your angle\n\n{angle}\n"
    tokens = 0
    with tempfile.TemporaryDirectory() as empty:
        answer = Path(empty) / "answer.md"
        cmd = ["codex", "exec", "-m", args.model, "--effort", args.effort, "--web-search", "live",
               "--sandbox", "read-only", "--skip-git-repo-check", "--ephemeral", "--ignore-user-config",
               "--no-subagents", "--json", "-o", str(answer)]
        for feature in DISABLED:
            cmd += ["--disable", feature]
        code, out, err = run(cmd + ["-"], args.timeout, input=prompt, cwd=empty,
                             env={**os.environ, "CODEX_HOME": home})
        text = answer.read_text().strip() if answer.exists() else ""
    errors = []
    for line in out.splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "turn.completed":
            tokens += event["usage"]["input_tokens"] + event["usage"]["output_tokens"]
        elif event.get("type") in ("error", "turn.failed"):
            errors.append(str(event.get("message") or event.get("error")))
    if code or not text:
        return number, tokens, (errors or err.strip().splitlines() or ["empty answer"])[-1][:200]
    partial = target.with_suffix(".tmp")
    partial.write_text(f"# Angle {number}: {angle}\n\n{text}\n")
    partial.rename(target)
    return number, tokens, None


def cast(folder, args):
    brief = (folder / "brief.md").read_text()
    angles = read_angles((folder / "angles.md").read_text())
    if not angles:
        sys.exit("swarm: angles.md has no angles")
    (folder / "findings").mkdir(exist_ok=True)
    for number, angle in enumerate(angles, 1):
        done = folder / "findings" / f"{number:02}.md"
        if done.exists() and done.read_text().split("\n", 1)[0] != f"# Angle {number}: {angle}":
            done.unlink()  # angles.md changed since this finding was written
    pending = [(n, a) for n, a in enumerate(angles, 1) if not (folder / "findings" / f"{n:02}.md").exists()]
    print(f"swarm: {len(pending)} seekers of {len(angles)} angles, {args.parallel} at a time", flush=True)
    start, tokens, failed = time.time(), 0, []
    # A bare CODEX_HOME keeps the user's global AGENTS.md out of the seekers' context.
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as home:
        auth, link = CODEX_HOME / "auth.json", Path(home) / "auth.json"
        link.symlink_to(auth)
        with ThreadPoolExecutor(args.parallel) as pool:
            jobs = [pool.submit(seek, n, a, brief, folder, home, args) for n, a in pending]
            for job in as_completed(jobs):
                number, used, error = job.result()
                tokens += used
                if error:
                    failed.append(number)
                print(f"  {number:02} {error or 'ok'}", flush=True)
        if not link.is_symlink() and link.exists():
            os.replace(link, auth)  # codex renewed the login by replacing the link: keep the new one
    found = sorted((folder / "findings").glob("[0-9]*.md"))[:len(angles)]
    urls = {u for f in found for u in re.findall(r"https?://[^\s)>\]\"'`]+", f.read_text())}
    print(f"swarm: {len(found)}/{len(angles)} findings, {len(urls)} distinct URLs, "
          f"{tokens / 1e6:.1f}M tokens, {time.time() - start:.0f} s")
    if failed:
        print(f"swarm: missing {sorted(failed)}; rerun the same command to retry them")
    return 0 if len(found) >= 0.8 * len(angles) else 1


def synthesize(folder, args):
    if not list((folder / "findings").glob("*.md")):
        sys.exit("swarm: no findings to synthesize; run cast first")
    start = time.time()
    code, out, err = run(["claude", "-p", "--model", args.model, "--effort", args.effort, "--safe-mode",
                          "--restricted", "--strict-mcp-config", "--no-session-persistence",
                          "--tools", READ_ONLY, "--allowedTools", READ_ONLY, "--output-format", "json"],
                         args.timeout, input=(REFERENCES / "synthesizer.md").read_text(), cwd=folder)
    try:
        answer = json.loads(out)
    except ValueError:
        answer = {}
    if code or answer.get("is_error") or not answer.get("result"):
        print(f"swarm: synthesis failed: {answer.get('result') or err.strip()[-300:] or code}", file=sys.stderr)
        return 1
    (folder / "synthesis.md").write_text(answer["result"].strip() + "\n")
    print(f"swarm: {folder / 'synthesis.md'}, {', '.join(answer.get('modelUsage', {}))}, {time.time() - start:.0f} s")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    for name, model, effort, timeout in (("cast", "gpt-6-luna", "medium", 600), ("synthesize", "opus", "xhigh", 3600)):
        command = commands.add_parser(name)
        command.add_argument("folder", type=Path)
        command.add_argument("--model", default=model)
        command.add_argument("--effort", default=effort)
        command.add_argument("--timeout", type=int, default=timeout)
        if name == "cast":
            command.add_argument("--parallel", type=int, default=10)
    args = parser.parse_args()
    folder = args.folder.resolve(strict=True)
    return cast(folder, args) if args.command == "cast" else synthesize(folder, args)


if __name__ == "__main__":
    sys.exit(main())
