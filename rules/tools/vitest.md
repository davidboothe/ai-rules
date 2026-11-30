# Vitest

Applies to: unit and integration tests. Implements `core/testing.md` with Vitest.
Written against: Vitest 5.1

## Layout and naming

- Unit tests: `thing.test.ts` next to `thing.ts`.
- Integration tests: `thing.integration.test.ts`. They run as a separate entry in `test.projects`, so the unit run stays fast and needs no services.
- Each package has its own config extending the shared preset in `packages/config`.

## Style

- Import `describe`, `it`, `expect`, and `vi` explicitly from `vitest`. `globals` stays at its default, `false`.
- One `describe` per unit under test; `it` names state the behavior.
- Prefer specific matchers (`toEqual`, `toHaveLength`, `toThrow(SomeError)`) over `toBeTruthy`.
- Use snapshots only for stable serialized output, and keep them small. Never update a snapshot without reading the diff.

## Test doubles

- Use the hand-written fakes for ports. `core/testing.md` says where they live and how other packages import them.
- Use `vi.fn()` to observe a side effect. Avoid `vi.mock()` of your own modules; needing it usually means a dependency should be passed in instead.
- The current time comes from the injected clock (`core/testing.md`), so a test passes a fixed clock. Use `vi.useFakeTimers()` only when the code under test schedules with `setTimeout` or `setInterval` (debounce, polling, backoff), and call `vi.useRealTimers()` in `afterEach`. Do not use `vi.setSystemTime` to stand in for a clock that should have been injected.

## Running

- While working, run the affected file or package, not the whole workspace.
- Run in non-watch mode (`vitest run`) when verifying. Watch mode never exits.
- Before finishing, run the unit project for every package you touched, and the integration project for any package whose data access or job handling changed.
