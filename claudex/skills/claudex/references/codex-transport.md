# Reaching Codex

Try these in order and use the first that works. Say which one you're using in the run's `run.md`.

## 1. Codex MCP server (preferred inside Claude Code)

If your tool list has a Codex tool (usually `mcp__codex__codex`, with `mcp__codex__codex-reply` for follow-ups), use it:

| Call | sandbox | approval-policy | cwd |
|---|---|---|---|
| Plan review, code review | `read-only` | `never` | repo root |
| Build, fixes | `workspace-write` | `never` | repo root |

Keep the returned conversation/thread id and use the reply tool for later rounds of the same phase, so Codex keeps its own context. Start a new conversation for each new phase.

To set it up (user's machine, once):

```bash
npm install -g @openai/codex
codex login
claude mcp add codex -- codex mcp-server
```

## 2. Codex CLI via `scripts/codex-run.sh`

If `codex` is on PATH but there's no MCP tool, use the bundled wrapper (it runs `codex exec` non-interactively and writes only Codex's final message to the output file):

```bash
bash <skill-dir>/scripts/codex-run.sh --check                       # exit 0 = codex found
bash <skill-dir>/scripts/codex-run.sh review <prompt.md> <out.md> [repo]   # read-only sandbox
bash <skill-dir>/scripts/codex-run.sh build  <prompt.md> <out.md> [repo]   # workspace-write sandbox
```

Write each prompt to `.claudex/<slug>/prompt-<phase>-<n>.md` first, so the run is reproducible. Each call is a fresh Codex session, so later rounds must include the previous review and response in the prompt (the protocol prompts already do this).

Run it in the background with a generous timeout: a build can take several minutes. Exit codes: `0` ok, `2` bad usage, `3` codex not installed, anything else is Codex's own failure — read the stderr it prints and report it; don't retry more than once.

## 3. No Codex

Offer a fresh Claude subagent as the reviewer (give it the same prompt and reply format). Label its reviews "same-model review, not Codex" in the files and the report, since the point of claudex is a different model's eyes. `builder=codex` can't fall back: stop and tell the user.
