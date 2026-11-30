# Playwright

Applies to: tests in `e2e/`. Implements `domains/web/e2e-testing.md` with Playwright. Read that file first.
Written against: Playwright 1.65

## Layout

```
e2e/
  tests/<feature-area>/   # one folder per feature area
  pages/                  # page objects
  fixtures/               # custom fixtures: signed-in user, seeded data
  playwright.config.ts
```

## Stages are tags

Every test has a stage tag and a feature-area tag.

```ts
test('creates an invoice', { tag: ['@smoke', '@billing'] }, async ({ page }) => { ... })
```

| Run | Command |
| --- | --- |
| Smoke | `playwright test --grep @smoke` |
| Regression stage only | `playwright test --grep @regression` |
| Both stages | `playwright test` |
| One area | `playwright test --grep @billing` |

- A test is `@smoke` or `@regression`, never both and never neither. A test with no stage tag is in neither run, so it would silently never execute.
- A `test:tags` script enforces this and CI runs it. Each of these listings must end with `Total: 0 tests`; the script checks the output, because the exit code is 0 either way.

```bash
playwright test --list --pass-with-no-tests --grep-invert "@smoke|@regression"     # no stage tag
playwright test --list --pass-with-no-tests --grep "(?=.*@smoke)(?=.*@regression)"  # both stage tags
```

- Wrap all of these commands in package scripts; `AGENTS.md` lists them.

## Locators and waiting

- Use `getByRole`, `getByLabel`, and `getByText` first. `getByTestId` is the fallback. No CSS or XPath selectors tied to styling or structure.
- Use web-first assertions (`await expect(locator).toBeVisible()`); they wait and retry.
- Never use `page.waitForTimeout`. Never use `{ force: true }` to get past an element that is not actionable.

## State and isolation

- Authenticate once in a setup project and reuse the storage state. Do not sign in through the UI in every test.
- Seed data in fixtures, by the two routes `domains/web/e2e-testing.md` allows, and make it unique per test so tests run in parallel.
- No test depends on another test having run.

## Debugging failures

- Read the error and the trace before changing the test. Decide whether the test or the app is wrong.
- Do not raise timeouts or add retries to hide a failure. `retries` stays `0`.
- Set `use.trace` to `'retain-on-failure'` in `playwright.config.ts`. Playwright's own default is `'off'`, and `'on-first-retry'` records nothing when there are no retries, so either would leave no trace to read.
