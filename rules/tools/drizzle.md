# Drizzle

Applies to: `packages/db`. Implements `concerns/data-access.md` with Drizzle ORM. Read that file first; this one only adds the Drizzle specifics.

## Package layout

```
packages/db/
  src/
    schema/         # table definitions (internal)
    client.ts       # creates the writable Database (internal)
    read-db.ts      # the ReadDb type and factory (internal)
    repositories/   # implement ports from @repo/core
    queries/        # read-only functions that take ReadDb
    unit-of-work.ts # transaction boundary
    index.ts        # the public API; the only export in package.json
  drizzle/          # generated SQL migrations
  drizzle.config.ts
```

`index.ts` exports repository factories, query functions, the unit of work, and read-model types. It never exports `db`, tables, or `ReadDb`.

## The read-only handle

```ts
// read-db.ts
import type { Database } from './client'

export type ReadDb = Pick<Database, 'select' | 'selectDistinct' | 'query'>

export function toReadDb(db: Database): ReadDb {
  return {
    select: db.select.bind(db),
    selectDistinct: db.selectDistinct.bind(db),
    query: db.query,
  }
}
```

- Build the handle as a real object, as above. A type cast would leave the write methods reachable at runtime.
- Do not add `insert`, `update`, `delete`, `execute`, or `transaction` to `ReadDb`.

## Queries

```ts
// queries/list-invoices.ts
export function listInvoices(db: ReadDb, params: { accountId: string; limit: number }): Promise<InvoiceListItem[]> { ... }
```

- Files in `queries/` import `ReadDb`, tables, and operators. They never import `client.ts`.
- Select explicit columns. Return a declared read-model type, not an inferred row type.
- The public API binds the handle, so callers write `queries.listInvoices({ accountId, limit })` and never see `ReadDb`.

## Repositories

- A repository factory takes an executor (the database or a transaction) and returns an object implementing the port from `@repo/core`.
- Map between rows and domain entities in one mapper per aggregate. `$inferSelect` and `$inferInsert` types stay inside this package.
- Use `.returning()` rather than a second read after a write.
- Multi-repository writes go through the unit of work, which wraps `db.transaction` and hands the use case repositories bound to that transaction.

## Schema and migrations

- One file per table or closely related group in `schema/`. Define relations and indexes next to the table.
- After a schema change, run `drizzle-kit generate` and commit the generated SQL with the schema change.
- Read the generated SQL before committing. Rename detection can produce a drop and add.
- Never edit an applied migration. Never run `drizzle-kit push` against a shared or production database.

## SQL safety

- Use the query builder. When raw SQL is needed, use the `sql` template tag so values are parameterized. Never build SQL by string concatenation, and never use `sql.raw` with input.

## Lint enforcement

Outside `packages/db`, lint bans these imports. Keep the rule in place.

```js
'no-restricted-imports': ['error', {
  patterns: [
    { group: ['drizzle-orm', 'drizzle-orm/*', 'drizzle-kit', 'pg', 'postgres'], message: 'Database access goes through @repo/db.' },
    { group: ['@repo/db/*'], message: 'Import from @repo/db only.' },
  ],
}]
```

Inside `packages/db`, apply a matching rule to `src/queries/**` that bans importing `../client`.

## Testing

- Repositories and queries have integration tests against real Postgres (a container, or PGlite for speed), with migrations applied.
- Do not mock Drizzle.
