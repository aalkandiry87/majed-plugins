# Review protocol

Prompts claudex sends, and the reply format both reviewers (Codex or Claude) must use. Replace `{…}` placeholders. Codex never sees the conversation, so every prompt stands alone.

## Reply format (all reviews)

```
VERDICT: APPROVE | REVISE | BLOCK

## Findings
### F1 [P0|P1|P2] <short title>
- Where: <file:line, or plan section>
- Problem: <what is wrong and what breaks because of it>
- Fix: <the concrete change>

### F2 ...

## Checked and fine
- <one line per area reviewed with no findings>
```

Severity:

| Level | Meaning | Blocks approval |
|---|---|---|
| **P0** | Wrong result, data loss, security hole, won't build/run, plan can't work | Yes |
| **P1** | Real bug in a likely path, missing step, missing test for risky logic, unhandled rollback | Yes |
| **P2** | Clarity, naming, small simplification, nice-to-have test | No |

Verdict rules: any open P0 → `BLOCK`. Any open P1 → `REVISE`. Only P2 or nothing → `APPROVE`. Zero findings is a valid review; don't invent findings to look thorough.

Finding IDs carry across rounds: a round-2 reviewer refers to `F3` from round 1 as `F3` and marks it `RESOLVED`, `STILL OPEN`, or `DISPUTED`. New findings continue the numbering.

## Author response format

```
F1 ACCEPT — <what changed, where>
F2 REJECT — <reason the reviewer can check: a file, a test, a constraint>
```

## Plan review prompt

```
You are reviewing an implementation plan before any code is written. Do not edit files.

Goal: {goal}
Extra instructions: {extra or "none"}
Repository root: {repo_root}
Plan file: {plan_path}

Read the plan, then read the code it touches to check its claims (files exist, APIs are what it says, the order of steps works).
Look hardest for: steps that won't work against the real code, missing steps (migrations, config, callers that also need changing), no rollback for risky changes, no test strategy for risky logic, scope creep beyond the goal.

{round >= 2: "Previous round findings and the author's responses are below. Mark each previous finding RESOLVED, STILL OPEN or DISPUTED, then add any new ones.\n\n" + previous review + response}

Reply in exactly this format:
{reply format block}
```

## Build prompt (builder=codex)

```
Implement the plan below in this repository. Work only inside {repo_root}.

Plan file: {plan_path}
Extra instructions: {extra or "none"}

Rules:
- Follow the plan. If a step is wrong against the real code, do the smallest correct thing and say so.
- Follow the repo's conventions (read AGENTS.md / CLAUDE.md / CONTRIBUTING.md if present).
- Add or update tests for the logic you change, and run them.
- Do not commit, push, or change git config. Do not touch files unrelated to the plan.

When done, reply with:
## Changed files
- <path> — <one line>
## Deviations from plan
- <or "none">
## Tests run
- <command> → <result>
```

## Code review prompt

```
You are reviewing uncommitted changes against the plan they implement. Do not edit files.

Goal: {goal}
Plan file: {plan_path}
Repository root: {repo_root}
Review the changes with: git diff {start_sha}   (and new untracked files: git status --short)

Check: does the code do what the plan says; bugs in edge cases and error paths; anything the plan required that's missing; tests that would actually catch a regression; security (injection, auth, secrets in code); things that break existing callers.

{round >= 2: previous review + builder response, same instruction as the plan prompt}

Reply in exactly this format:
{reply format block}
```

## Fix prompt (builder=codex, after a code review)

```
A reviewer found the issues below in your changes. For each finding: fix it, or reject it with a reason the reviewer can check. Do not commit.

{review}

Reply with one line per finding: "F<n> ACCEPT — <what changed>" or "F<n> REJECT — <reason>", then "## Tests run".
```
