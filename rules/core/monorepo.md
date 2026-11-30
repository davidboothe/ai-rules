# Monorepo layout

Applies to: repository structure and package boundaries. Assumes pnpm workspaces; `@repo/*` stands for this project's package scope.

## Layout

```
apps/
  web/        # delivery: the web app
  worker/     # delivery: background job processor
packages/
  core/       # domain + application: entities, use cases, ports
  db/         # infrastructure: ORM, schema, migrations, repositories, queries
  queue/      # infrastructure: the job queue adapter
  ui/         # shared presentational components and their stories
  config/     # shared tsconfig, lint, and test presets
e2e/          # end-to-end tests against the running system
```

- `apps/*` are deployable and thin. Logic that two apps need lives in a package.
- `packages/core` has no framework, ORM, or HTTP dependency.
- Apps never import from another app.
- Infrastructure packages (`db`, `queue`) never import each other. Each implements ports from `core`, and the app's composition root brings them together.

## Allowed dependencies

| Package | May import |
| --- | --- |
| `packages/config` | nothing internal |
| `packages/core` | nothing internal |
| `packages/db` | `core` |
| `packages/queue` | `core` |
| `packages/ui` | nothing internal |
| `apps/*` | `core`, `db`, `queue`, `ui` |
| `e2e` | `core`, `db` |

- Every package may also use `config` as a dev dependency, for its presets only.
- `e2e` imports `core` and `db` only to seed and clean up test data, through the same repositories the apps use. It never opens its own database connection.
- Adding an arrow that is not in this table is an architecture change. Ask first.

What enforces the table:

- The `dependencies` in each `package.json` are the arrows. pnpm does not let a package resolve a workspace package it has not declared, so an import along a missing arrow fails to resolve. Adding an internal dependency is the change to ask about.
- Node and the bundlers refuse a deep import (`@repo/db/src/...`) that the package's `exports` does not list.
- Neither stops a relative path into another package (`../../packages/db/src/...`). Lint does, where a tool file configures it; otherwise this one is on you.

## Package rules

- Every package declares its public API in the `exports` field of its `package.json`. Import a package by name (`@repo/db`) or by a subpath it exports (`@repo/core/testing`), never by deep path (`@repo/db/src/...`) or by relative path across packages.
- A package lists every dependency it imports in its own `package.json`. Do not rely on hoisting.
- Internal dependencies use `workspace:*`.
- Keep one version of each third-party dependency across the workspace.
- Each package provides the same script names (`typecheck`, `lint`, `test`) so they can be run uniformly from the root.

## Creating a new package

Create one when code has a second consumer or needs a boundary enforced (for example, isolating a vendor SDK). Do not create one to organize a single app's folders.
