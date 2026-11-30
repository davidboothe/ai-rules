# ai-rules

Opinionated rule files for AI coding agents. Copy a set into a project once; from then on the project owns and evolves its copy.

The rules work with any agent that reads `AGENTS.md`. A one-line `CLAUDE.md` that imports `AGENTS.md` is included for Claude Code.

## Install into a project

```bash
scripts/install.sh nuxt-monorepo /path/to/your/repo
```

This copies the profile's rule files to `ai-rules/` in the target, and adds an `AGENTS.md` that tells agents which rules to read for which paths. Existing `AGENTS.md` and `CLAUDE.md` files are never overwritten. Then fill in the placeholders in `AGENTS.md`: the product description and the real commands.

Options:

- `--dir <name>` — use a different folder name than `ai-rules`.
- `--swap <old>=<new>` — replace one rule file with another, for example `--swap tools/drizzle.md=tools/prisma.md`.

## How the rules are organized

| Layer | Question it answers | Examples |
| --- | --- | --- |
| `rules/core/` | How do we build anything? | Working agreement, architecture, monorepo, testing |
| `rules/domains/` | What does this kind of app need? | `web/` |
| `rules/concerns/` | How do we solve a problem that crosses domains? | Data access, background jobs |
| `rules/frameworks/` | What does this framework change? | Vue, Nuxt |
| `rules/tools/` | How does this library implement a concern? | Drizzle, pg-boss, Vitest, Playwright, Storybook |

Concerns state the contract without naming a tool; tool files implement it. That is what lets one ORM or test runner be swapped for another without touching the rest.

A profile in `profiles/` is a named combination of these files plus the `AGENTS.md` router for it.

## Profiles

| Profile | For |
| --- | --- |
| `nuxt-monorepo` | Nuxt web app and background worker in a pnpm monorepo, Postgres with Drizzle, pg-boss, Vitest, Playwright, Storybook |

## The opinions, briefly

- Clean architecture and SOLID, with single responsibility applied strictly.
- Monorepo: thin apps, logic in packages.
- The ORM is isolated in one package. Writes go through repositories; display reads go through a query layer that has no write methods. Package exports and lint enforce both.
- Nuxt auto-imports are off; imports are explicit.
- Unit tests first, stories for every custom component, and e2e tests split into smoke and regression stages.

## Contributing

See `AGENTS.md` for where a new rule goes and how to write one.
