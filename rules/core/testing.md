# Testing

Applies to: all code. Tool-specific detail is in the tool file for your test runner, listed in `AGENTS.md`.

## What to test where

| Stage | Covers | Runs |
| --- | --- | --- |
| Unit | Domain rules, use cases, pure functions, composables | On every change; seconds |
| Integration | Repositories and queries against a real database; job handlers against a real queue | On every change to that package |
| Component | UI components in isolation through stories | On every UI change |
| E2E smoke | The few happy paths the product cannot ship without | Every pull request and after each deploy |
| E2E regression | Full behavior, grouped by feature area | Nightly, before releases, and after dependency upgrades |

Push each test to the lowest stage that can catch the bug. Most tests are unit tests.

## Unit tests

- Every use case and every domain rule has unit tests. Cover the happy path, each rule violation, and boundary values.
- Test behavior through the public API of the module. Do not assert on private functions or call order.
- Use fakes for ports: a small in-memory implementation of the interface. Reserve mocks and spies for checking that a side effect happened (an email was sent).
- Each port has one fake, in a file next to the port (`invoice-repository.fake.ts`). The package that owns the port exports its fakes from a `testing` entry in its `exports` (`@repo/core/testing`), so other packages share the fake without a deep import and it stays out of the production entry.
- No network, database, or randomness. Code never reads the system clock; pass the clock and id generator in as dependencies, and give tests a fixed one.
- Test files sit next to the code: `create-invoice.ts` and `create-invoice.test.ts`.

## Integration tests

- Repositories and queries run against a real database engine, not a mock of the ORM. A mocked ORM proves nothing about the SQL.
- Each test owns its data and leaves no state behind.
- Name them `*.integration.test.ts` so they can be run separately.

## Writing tests

- Test names state the behavior: `rejects an invoice with no line items`.
- One reason to fail per test. Arrange, act, assert, in that order.
- Build test data with small factory functions that take overrides, not shared mutable fixtures.
- A flaky test is a bug. Fix the cause; do not add retries or sleeps.

## When changing code

- New behavior: add tests in the same change.
- Bug fix: first add a test that fails because of the bug.
- Refactor: tests stay unchanged. If they must change, the refactor changed behavior.
