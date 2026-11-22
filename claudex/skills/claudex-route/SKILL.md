---
name: claudex-route
description: Decides whether a plan, feature, bug fix or diff is worth a second opinion from Codex, and recommends the exact claudex command to run (or says to skip it). Use when the user says "claudex-route", "recommend a second opinion", "should Codex review this", "is this worth a second look", "do we need a review before we build", or asks which claudex mode, rounds or builder to use. It recommends only; it runs claudex when the user says go.
---

# claudex-route

Give one recommendation: **skip**, **plan review**, **code review**, or **full claudex**, with the command line to run it. Base it on the actual work in front of you — read the plan or diff first, don't score from the title.

## 1. Identify the target

"This plan / this feature / this diff" comes from the conversation. If there's a plan file, read it; if there's uncommitted work, look at `git diff --stat`. If nothing concrete is in reach, ask one question.

## 2. Score the risk

One point per factor that's true. Note the evidence for each in a few words.

| Factor | True when |
|---|---|
| **Irreversible** | Data migration, deletes, schema change, sent messages, payments, public release |
| **Wide blast radius** | Touches auth, billing, shared libraries, config used everywhere, or more than ~10 files |
| **Security-sensitive** | Input handling, permissions, secrets, tokens, external callbacks |
| **Unfamiliar ground** | Code nobody here has worked in this session, or a new library/API |
| **Ambiguous spec** | Requirements have open questions or multiple valid readings |
| **Hard to test** | No tests near the change, concurrency, timing, external services |
| **Big** | The plan has more than ~8 steps or the change is more than a few hundred lines |

## 3. Recommend

| Score | Stage: plan only, nothing built | Stage: code exists |
|---|---|---|
| 0–1 | **Skip.** Say why in one line. | **Skip**, or `mode=review, rounds=1` if the user wants a sanity check |
| 2–3 | `claudex this plan, mode=review, rounds=2` | `claudex this diff, mode=review, rounds=2` |
| 4+ | `claudex this feature, rounds=3` (full: plan review, build, code review) | `claudex this diff, mode=review, rounds=3` |

Adjustments:

- **Irreversible** counts double: any irreversible plan gets at least a plan review with `rounds=3`.
- Suggest `builder=codex` only when the user wants Codex to do the building, or the work is mechanical and well specified (score ≤ 3 and spec isn't ambiguous). Then Claude reviews Codex's code.
- If the plan is in a file, include `plan=<path>`.

## 4. Output

```
Recommendation: <Skip | Plan review | Code review | Full claudex>
Why: <the 1–3 factors that drove it, with evidence>
Run: claudex this plan, mode=review, plan=docs/migration.md, rounds=3
Focus for the reviewer: <the 1–3 things a second model should look hardest at>
```

Then ask once whether to run it. When the user says go, invoke the `claudex` skill with that command line plus the focus points as extra instructions.
