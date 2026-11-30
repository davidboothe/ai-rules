# Working agreement

Applies to: every task in this repository.

## Before you change code

- Read the rule files that `AGENTS.md` routes to for the paths you will touch.
- Read the neighboring code first and match its patterns. Existing conventions beat your defaults.
- If the request is ambiguous in a way that changes the design, ask. Otherwise pick the conventional option, say which one you picked, and continue.

## Scope

- Make the smallest change that fully solves the task. No drive-by refactors, renames, or reformatting.
- Do not add a dependency without asking. Say what it is for and what the alternative is.
- Do not edit generated files, lockfiles by hand, or applied database migrations.

## Definition of done

A task is done only when all of these hold. The exact commands are in `AGENTS.md`.

1. Typecheck passes for every package you touched.
2. Lint passes with no new suppressions.
3. Unit tests pass, and new behavior has new tests (see `core/testing.md`).
4. The other test runs that the rule files for the touched paths require also pass: integration tests after a data access or job change, story tests after a component change, the e2e smoke stage after a change to a user-facing flow.
5. UI changes have updated stories; user-facing flows have updated e2e tests where one already covers that flow.
6. You report what you ran and the real result. If something failed or was skipped, say so.

## Tests are not negotiable

- Never delete, skip, or weaken a test to get a green run. If a test is wrong, explain why and fix the test deliberately.
- A bug fix starts with a test that fails for the bug.

## Stop and ask before

- Destructive or irreversible changes: dropping columns or tables, deleting data, rewriting git history.
- Changing a public contract: API response shapes, job payloads, exported package APIs.
- Working around a rule in these files. If a rule blocks a good solution, say so instead of bypassing it quietly.

## When rules and code disagree

- New code follows the rules. Do not mass-migrate old code unless asked; mention the mismatch instead.
- These files belong to this project. When a convention changes on purpose, update the rule in the same change.
