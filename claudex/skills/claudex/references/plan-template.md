# Plan template

Use this shape for the plan file. Cut sections that don't apply; don't pad.

```markdown
# <Feature name>

## Goal
One or two sentences: what the user gets when this is done.

## Out of scope
- What this deliberately doesn't do.

## Current state
What exists today that this touches (real file paths, real function names).

## Steps
1. <change> — `path/to/file` — why
2. ...

## Data / migrations
Schema or data changes, order of operations, and how to roll back. "None" if none.

## Tests
- What new or changed tests prove it works, and which existing suite must stay green.

## Risks
- <risk> → <mitigation>

## Done when
- Checkable conditions (tests pass, endpoint returns X, page shows Y).
```
