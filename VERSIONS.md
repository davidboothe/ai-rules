# Versions the rules were written against

The rule files in `rules/frameworks/` and `rules/tools/` make claims that are only true for certain versions of a framework or tool. This table records the exact version each claim was checked against, so a later pass can compare it with the current release and update the rules. `scripts/install.sh` does not copy this file; each framework and tool file carries its own `Written against:` line instead.

"Verified" means the claim was checked against the published npm package: its source, its type definitions, or a scratch project that was type-checked, built, or run. The official documentation sites were not reachable when this was written.

| Name | npm package | Version verified | Date verified | Rule files that depend on it | Release notes |
| --- | --- | --- | --- | --- | --- |
| Nuxt | `nuxt` | 4.7.1 | 2026-11-30 | `frameworks/nuxt.md`, `frameworks/nuxt-data-fetching.md` | github.com/nuxt/nuxt/releases; upgrade guide at nuxt.com/docs/4.x/getting-started/upgrade |
| Nitro (installed by Nuxt) | `nitropack` | 2.14.0 | 2026-11-30 | `frameworks/nuxt.md` | github.com/nitrojs/nitro/releases |
| h3 (installed by Nuxt) | `h3` | 1.15.11 | 2026-11-30 | `frameworks/nuxt.md` | github.com/h3js/h3/releases |
| Vue | `vue` | 3.5.46 | 2026-11-30 | `frameworks/vue.md`, `frameworks/nuxt.md` | github.com/vuejs/core/blob/main/CHANGELOG.md |
| vue-tsc | `vue-tsc` | 3.3.14 (with TypeScript 6.0.3) | 2026-11-30 | `frameworks/nuxt.md` | github.com/vuejs/language-tools/blob/master/CHANGELOG.md |
| Drizzle ORM | `drizzle-orm` | 0.45.4 (with `pg` 8.23.1) | 2026-11-30 | `tools/drizzle.md`, `tools/pg-boss.md` | github.com/drizzle-team/drizzle-orm/releases |
| drizzle-kit | `drizzle-kit` | 0.31.11 | 2026-11-30 | `tools/drizzle.md` | github.com/drizzle-team/drizzle-orm/releases |
| pg-boss | `pg-boss` | 12.40.0 | 2026-11-30 | `tools/pg-boss.md` | github.com/timgit/pg-boss/releases |
| Vitest | `vitest` | 5.1.2 | 2026-11-30 | `tools/vitest.md` | github.com/vitest-dev/vitest/releases |
| Playwright | `@playwright/test` | 1.65.1 | 2026-11-30 | `tools/playwright.md` | github.com/microsoft/playwright/releases |
| Storybook | `storybook`, `@storybook/vue3-vite` | 10.6.9 | 2026-11-30 | `tools/storybook.md` | github.com/storybookjs/storybook/blob/next/CHANGELOG.md and `MIGRATION.md` in the same repository |
| ESLint | `eslint` | 10.16.0 | 2026-11-30 | `tools/drizzle.md` | github.com/eslint/eslint/releases |
| pnpm | `pnpm` | 12.23.0 | 2026-11-30 | `core/monorepo.md`, `concerns/data-access.md` | github.com/pnpm/pnpm/releases |
| Node.js | (runtime) | 22.23.5 | 2026-11-30 | none directly; everything above was run on it | nodejs.org/en/blog/release |

The release-note locations are from memory and were not opened; correct any that have moved.

## What was checked, and what to re-check first

| Package | Claims in the rules that depend on the version |
| --- | --- |
| `nuxt` | `app/` as the source directory with fallback to the root; the `~`, `~~`, `#shared`, `#server` aliases; `#imports` and `#components` with auto-imports off; built-in components staying global; the four generated TypeScript projects and the `typescript.*TsConfig` options; `useAsyncData`/`useFetch` defaults (`deep: false`, `undefined`, `status`, `pending`), key sharing and its warnings, cache purge on unmount; `status`/`statusText` on errors |
| `nitropack`, `h3` | Server code imports from `h3` and `nitropack/runtime` without declaring them; validated readers; `#imports` breaking in `server/` once the app uses typed `$fetch`. Nuxt 4.7's own schema turns `experimental.nitroAutoImports` off at `future.compatibilityVersion: 5` and has code paths for Nitro 3, so re-check all of this at the next major |
| `vue` | Reactive props destructure on by default; the compile error for passing a destructured prop to `watch`; `useTemplateRef`, `useId`, `onWatcherCleanup` |
| `vue-tsc` | `checkUnknownComponents` defaulting to `false` and reporting an unimported component when `true` |
| `drizzle-orm` | The members of `ReadDb` and the shape of what `db.with()` returns; `db.transaction` |
| `drizzle-kit` | `generate` prompting interactively on a possible rename |
| `pg-boss` | `perJobResults` and the `completed`/`failed`/`deadletter` statuses; `fromDrizzle`; the `db` option of `send`; queue option names; `batchSize` default; `stop({ graceful })` |
| `vitest` | `globals` defaulting to `false`; `test.projects` |
| `@playwright/test` | `trace` defaulting to `'off'` and the `'retain-on-failure'` value; `--list`, `--grep`, `--grep-invert`, `--pass-with-no-tests` output and exit codes; the `tag` option |
| `storybook` | `Meta`/`StoryObj` from the framework package; `storybook/test`; `canvas` in the `play` context |
| `eslint` | The `regex` form of `no-restricted-imports` patterns, and that the rule ignores `import()` and `require` |
| `pnpm` | An undeclared workspace package failing to resolve |

## Refreshing

1. For each row, get the current version: `npm view <package> version`. If major and minor are unchanged, update nothing for that row.
2. Otherwise read the release notes between the two versions for anything in that row's "claims" list above, then read the listed rule files line by line against the new version.
3. Verify, do not recall. Install the new version into a scratch directory outside this repository and check each claim in its source or types, or in a small project that you type-check, build, and run. For Nuxt, scaffold a minimal app with the config block from `frameworks/nuxt.md`.
4. Update the rule text. Keep each file under roughly 100 lines and state each rule once (see `AGENTS.md`).
5. Update the `Written against:` line in every rule file you checked, and this table's version and date. A row you could not check gets "not verified" in the version column rather than a guess.
6. If a rule file gained a claim about a package that has no row, add the row.
7. Run `scripts/install.sh <profile> <empty-temp-dir>` for each profile and confirm it completes.
