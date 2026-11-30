# Vitest

Applies to: unit and integration tests. Implements `core/testing.md` with Vitest.

## Layout and naming

- Unit tests: `thing.test.ts` next to `thing.ts`.
- Integration tests: `thing.integration.test.ts`. They run as a separate Vitest project so the unit run stays fast and needs no services.
- Each package has its own config extending the shared preset in `packages/config`.

## Style

- Import `describe`, `it`, `expect`, and `vi` explicitly from `vitest`. Globals are off.
- One `describe` per unit under test; `it` names state the behavior.
- Prefer specific matchers (`toEqual`, `toHaveLength`, `toThrow(SomeError)`) over `toBeTruthy`.
- Use snapshots only for stable serialized output, and keep them small. Never update a snapshot without reading the diff.

## Test doubles

- Use hand-written fakes for ports (an in-memory repository that implements the interface). Keep them next to the port so every test shares one fake.
- Use `vi.fn()` to observe a side effect. Avoid `vi.mock()` of your own modules; needing it usually means a dependency should be passed in instead.
- Control time with `vi.useFakeTimers()` or an injected clock. Restore in `afterEach`.

## Running

- While working, run the affected file or package, not the whole workspace.
- Run in non-watch mode (`vitest run`) when verifying. Watch mode never exits.
- Before finishing, run the unit project for every package you touched, and the integration project for any package whose data access or job handling changed.
