# AGENTS.md

<!-- Replace this paragraph: one or two sentences on what this product is and who uses it. -->

This is a pnpm monorepo: a Nuxt web app, a background worker, and shared packages. The rules for working here are in `ai-rules/`. They belong to this repository; edit them as conventions change.

## Always read first

- `ai-rules/core/working-agreement.md` — how to work, and what "done" means.
- `ai-rules/core/architecture.md` — layering and SOLID.

## Read before touching these paths

| Working in | Read |
| --- | --- |
| Anything structural: new package, new dependency between packages | `ai-rules/core/monorepo.md` |
| `apps/web` | `ai-rules/frameworks/nuxt.md`, `ai-rules/frameworks/vue.md`, `ai-rules/domains/web/architecture.md` |
| `apps/web/app`: pages, composables, anything that fetches or renders on the server | `ai-rules/frameworks/nuxt-data-fetching.md` |
| `apps/web/app/components`, `packages/ui`, any `*.vue` or `*.stories.ts` | `ai-rules/frameworks/vue.md`, `ai-rules/domains/web/ui-components.md`, `ai-rules/tools/storybook.md` |
| `packages/core` | `ai-rules/core/architecture.md`, `ai-rules/core/testing.md` |
| `packages/db`, or any code that needs data | `ai-rules/concerns/data-access.md`, `ai-rules/tools/drizzle.md` |
| `apps/worker`, `packages/core/src/jobs`, `packages/db/src/queue`, or any code that enqueues a job | `ai-rules/concerns/background-jobs.md`, `ai-rules/tools/pg-boss.md` |
| Any `*.test.ts` | `ai-rules/core/testing.md`, `ai-rules/tools/vitest.md` |
| `e2e/` | `ai-rules/domains/web/e2e-testing.md`, `ai-rules/tools/playwright.md` |

Rule files refer to "the tool file for your ORM" (or queue, test runner, e2e runner, story tool). Those are the `ai-rules/tools/` files in this table.

## Three rules that are easy to break

1. Only `packages/db` imports the ORM, and it exports one factory, never a database handle. Writes go through repositories; display reads go through queries.
2. This is Nuxt 4: the Vue app is in `apps/web/app`, and auto-imports are off. Every identifier is imported explicitly.
3. Never delete, skip, or weaken a test to make a run pass.

## Commands

<!-- Replace with this repository's real scripts. -->

| Purpose | Command |
| --- | --- |
| Install | `pnpm install` |
| Typecheck one package | `pnpm --filter <package> typecheck` (`nuxt typecheck` in `apps/web`) |
| Lint one package | `pnpm --filter <package> lint` |
| Unit tests for one package | `pnpm --filter <package> test` |
| Integration tests for one package | `pnpm --filter <package> test:integration` |
| Story tests | `pnpm --filter <package> test:stories` |
| E2E smoke | `pnpm --filter e2e test:smoke` |
| E2E regression | `pnpm --filter e2e test:regression` |
| E2E, both stages | `pnpm --filter e2e test` |
| E2E stage-tag check | `pnpm --filter e2e test:tags` |
| Generate a migration | `pnpm --filter @repo/db db:generate` |

## Project specifics

<!-- Add what an agent cannot infer from the code: package scope, environments, deployment notes, known gotchas. -->
