# Data access

Applies to: any code that reads or writes the database. Builds on `core/architecture.md` and `core/monorepo.md`. ORM-specific detail is in the tool file for your ORM, listed in `AGENTS.md`.

## The shape

All database access lives in `packages/db`. It is the only package that imports the ORM or the database driver. The web app and the worker both use it, so neither owns the data layer.

There are two paths, and they are deliberately separate:

| Path | Used for | Lives in | Returns |
| --- | --- | --- | --- |
| Repository | Every write, and reads a use case needs to make a decision | `packages/db/src/repositories` | Domain entities |
| Query | Reads for display: lists, detail views, reports, search | `packages/db/src/queries` | Plain read models shaped for the caller |

## The public API: one factory

`packages/db` exports one function, `createDataAccess(config)`, plus the read-model types. Each app's composition root calls it once and hands the parts to whatever needs them.

| Returned | What it is |
| --- | --- |
| `repositories` | Implementations of the repository ports. Each call commits on its own. |
| `queries` | The query functions, already bound to the read-only handle. Callers pass parameters only. |
| `unitOfWork` | `run(work)` calls `work` with repositories bound to one transaction. It commits when `work` resolves and rolls back when it throws. |
| `close` | Closes the connections at shutdown. |

- The factory opens the connection itself from `config` and keeps the database handle in its closure. Nothing it returns exposes the handle, a transaction object, or the schema.
- Do not export anything that takes or returns a handle (a repository factory, a client getter). A caller that holds the handle can write with it without ever importing the ORM, and no lint rule sees that.
- It is a function, not a module-level instance, so each app and each integration test creates its own with its own configuration.
- `UnitOfWork` is a port declared in `packages/core`, like the repository ports.
- The job queue is not part of this package or this factory. It has its own package and factory; see `concerns/background-jobs.md`.

## Writes: repositories

- Every insert, update, and delete goes through a repository. There is no other write path.
- The repository interface (port) is declared in `packages/core`, next to the use cases that need it. The implementation is in `packages/db`.
- A repository works on one aggregate and speaks domain language: `save(invoice)`, `findById(id)`. No `updateWhere`, no generic CRUD base class.
- Repositories take and return domain entities. ORM row types never leave `packages/db`.
- Business rules live in the domain and use cases, not in the repository. A repository persists; it does not decide.
- A use case that writes to more than one repository does it inside `unitOfWork.run`, so the writes share one transaction.

## Reads: queries

- A query is a function that takes a read-only database handle and parameters, and returns a plain object.
- The read-only handle has no insert, update, delete, or transaction methods, so a query module cannot write by mistake. It is a guard in the type system, not a database permission; where a hard guarantee is needed, connect queries with a read-only database role.
- Queries may join freely and return exactly what the screen needs. They skip domain entities on purpose.
- Delivery code (HTTP handlers, job handlers) may call queries directly. A read does not need a use case unless it enforces a business rule.
- Authorization filters (tenant, owner) are parameters of the query, never left to the caller to apply afterward.

## Enforcement

Three layers hold this in place. Keep all three; none is complete alone.

1. Exports. `packages/db` exports `createDataAccess` and read-model types, and nothing else. An app has no handle and no schema to build a write from. This layer holds however the import is written.
2. Dependencies. Only `packages/db` lists the ORM and driver in its `package.json`. Elsewhere they do not resolve, whether imported statically, with `import()`, or with `require` (see `core/monorepo.md`).
3. Lint. Outside `packages/db`, a static import of the ORM, the driver, a deep path into `@repo/db`, or a relative path into `packages/db` is an error. Inside it, files in `queries/` may not import the writable client. Lint does not see `import()` or `require`; layers 1 and 2 cover those for package names.

Nothing automatic catches a dynamic import of a relative path into `packages/db`. Never write one.

If you need data and no repository method or query exists, add one in `packages/db`. Never reach for the ORM from an app, and never loosen an export, a dependency list, or a lint rule to get there.

## Schema changes

- Change the schema, generate a migration, and commit both together.
- Never edit a migration that has been applied anywhere. Add a new one.
- Destructive migrations (drop, rename, type narrowing) need approval and a plan for existing data.
