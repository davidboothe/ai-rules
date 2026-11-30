# Data access

Applies to: any code that reads or writes the database. Builds on `core/architecture.md`. ORM-specific detail is in the matching `tools/` file.

## The shape

All database access lives in `packages/db`. It is the only package that imports the ORM or the database driver. The web app and the worker both use it, so neither owns the data layer.

There are two paths, and they are deliberately separate:

| Path | Used for | Lives in | Returns |
| --- | --- | --- | --- |
| Repository | Every write, and reads a use case needs to make a decision | `packages/db/src/repositories` | Domain entities |
| Query | Reads for display: lists, detail views, reports, search | `packages/db/src/queries` | Plain read models shaped for the caller |

## Writes: repositories

- Every insert, update, and delete goes through a repository. There is no other write path.
- The repository interface (port) is declared in `packages/core`, next to the use cases that need it. The implementation is in `packages/db`.
- A repository works on one aggregate and speaks domain language: `save(invoice)`, `findById(id)`. No `updateWhere`, no generic CRUD base class.
- Repositories take and return domain entities. ORM row types never leave `packages/db`.
- Business rules live in the domain and use cases, not in the repository. A repository persists; it does not decide.
- A use case that writes to more than one repository does so inside one transaction, provided by `packages/db` as a unit of work.

## Reads: queries

- A query is a function that takes a read-only database handle and parameters, and returns a plain object.
- The read-only handle has no insert, update, delete, or transaction methods. A query module cannot write even by mistake.
- Queries may join freely and return exactly what the screen needs. They skip domain entities on purpose.
- Delivery code (HTTP handlers, job handlers) may call queries directly. A read does not need a use case unless it enforces a business rule.
- Authorization filters (tenant, owner) are parameters of the query, never left to the caller to apply afterward.

## Enforcement

These are not conventions to remember; each one is enforced by tooling. Keep the enforcement intact.

1. `packages/db` exports only repositories, queries, the unit of work, and read-model types. It does not export the ORM client, the schema, or the read-only handle.
2. Only `packages/db` lists the ORM and driver in its `package.json`. Other packages cannot resolve them.
3. Lint bans ORM and driver imports, and deep imports into `@repo/db`, everywhere outside `packages/db`.
4. Inside `packages/db`, files in `queries/` may not import the writable client.

If you need data and no repository method or query exists, add one in `packages/db`. Never reach for the ORM from an app, and never loosen an export or lint rule to get there.

## Schema changes

- Change the schema, generate a migration, and commit both together.
- Never edit a migration that has been applied anywhere. Add a new one.
- Destructive migrations (drop, rename, type narrowing) need approval and a plan for existing data.
