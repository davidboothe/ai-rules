# End-to-end testing

Applies to: tests in `e2e/`. Builds on `core/testing.md`. Tool detail is in the tool file for your e2e runner, listed in `AGENTS.md`.

## Stages

Every e2e test belongs to exactly one stage.

| Stage | Contents | Budget | Runs |
| --- | --- | --- | --- |
| Smoke | Happy path of each feature the product cannot ship without: sign in, the core create/read flow, checkout | A few minutes total | Every pull request, after every deploy |
| Regression | Everything else: alternate paths, permissions, validation, edge cases | No fixed budget | Nightly, before releases, after framework or dependency upgrades |

- The stages do not overlap, so the regression stage alone skips every smoke test. Nightly and pre-release runs execute both stages.
- Regression tests are also tagged by feature area so one area can be run alone.
- Adding to smoke is a deliberate decision. If the suite outgrows its budget, demote tests to regression.

## What belongs in e2e

- User-visible flows across the real stack. One test follows one user goal from start to finish.
- Not business-rule permutations (unit tests) and not component states (stories).

## Writing tests

- Locate elements the way a user does: by role, label, or visible text. Use a test id only when nothing user-facing is stable.
- Never wait for a fixed time. Wait for the condition: an element, a URL, a response.
- Each test creates the data it needs and can run alone, in any order, in parallel.
- Set up state through the app's HTTP API or by seeding through `@repo/db` repositories (the arrow `core/monorepo.md` allows for `e2e`), not by clicking through the UI. Only the behavior under test goes through the UI. No SQL and no database driver in `e2e/`.
- Put repeated page interactions in page objects or helper functions. Tests read as user steps.
- No conditional logic that makes a test pass either way.

## When changing features

- If your change alters a flow an e2e test covers, update that test in the same change.
- A new critical flow gets a smoke test. Other new flows get regression tests when asked or when the risk warrants it.
- Run the smoke stage before declaring a UI flow change done.
