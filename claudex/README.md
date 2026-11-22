# claudex

Claude and Codex as a pair: one writes the plan or the code, the other reviews it, round by round, until it's approved.

## Skills

| Skill | What it does |
|---|---|
| `claudex` | Runs the loop: plan → plan review → build → code review → verify → report |
| `claudex-route` | Looks at a plan or diff and recommends whether a second opinion is worth it, and the exact `claudex` command |

## Install

```
/plugin install claudex --marketplace majedphotos/majed-plugins
```

## Usage

```
claudex this feature — plan and implement it
claudex this plan, mode=review, plan=docs/migration.md, rounds=3
claudex this feature, builder=codex
claudex-route: Recommend a second opinion on this plan before we build.
```

Options: `mode=full|plan|review|build`, `plan=<path>`, `rounds=1-5` (default 2), `builder=claude|codex` (default claude; the reviewer is always the other one).

Each run keeps its plan reviews, responses, code reviews and test results in `.claudex/<slug>/` (git-excluded), so you can read why something was accepted or rejected.

## Codex setup (once)

```bash
npm install -g @openai/codex
codex login
claude mcp add codex -- codex mcp-server   # optional: lets Claude call Codex as a tool
```

Without the MCP server it uses the `codex` CLI. Without Codex at all, it offers a fresh Claude reviewer instead, labelled as a same-model review.
