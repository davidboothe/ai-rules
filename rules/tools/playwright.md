# Playwright

Applies to: tests in `e2e/`. Implements `domains/web/e2e-testing.md` with Playwright. Read that file first.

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
| Full regression | `playwright test --grep @regression` |
| One area | `playwright test --grep @billing` |

- A test is `@smoke` or `@regression`, never both and never neither.
- Wrap these commands in package scripts; `AGENTS.md` lists them.

## Locators and waiting

- Use `getByRole`, `getByLabel`, and `getByText` first. `getByTestId` is the fallback. No CSS or XPath selectors tied to styling or structure.
- Use web-first assertions (`await expect(locator).toBeVisible()`); they wait and retry.
- Never use `page.waitForTimeout`. Never use `{ force: true }` to get past an element that is not actionable.

## State and isolation

- Authenticate once in a setup project and reuse the storage state. Do not sign in through the UI in every test.
- Seed data through fixtures that call the API or database, and make it unique per test so tests run in parallel.
- No test depends on another test having run.

## Debugging failures

- Read the error and the trace before changing the test. Decide whether the test or the app is wrong.
- Do not raise timeouts or add retries to hide a failure.
- Leave trace recording at the configured default (on first retry) rather than turning it on for every run.
