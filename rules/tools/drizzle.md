# Drizzle

Applies to: `packages/db`. Implements `concerns/data-access.md` with Drizzle ORM on Postgres. Read that file first; this one only adds the Drizzle specifics.
Written against: drizzle-orm 0.45, drizzle-kit 0.31

## Package layout

```
packages/db/
  src/
    schema/         # table definitions (internal)
    client.ts       # createDatabase(pool): the writable Database (internal)
    read-db.ts      # the ReadDb type and toReadDb (internal)
    repositories/   # implement ports from @repo/core; take a Database or a transaction
    queries/        # read-only functions that take ReadDb
    index.ts        # createDataAccess and read-model types; the only entry in package.json exports
  drizzle/          # generated SQL migrations
  drizzle.config.ts
```

## The factory (`index.ts`)

```ts
export function createDataAccess(config: { connectionString: string }) {
  const pool = new Pool({ connectionString: config.connectionString })
  const db = createDatabase(pool)
  return {
    repositories: repositoriesFor(db),
    queries: bindQueries(toReadDb(db)),
    unitOfWork: { run: (work) => db.transaction((tx) => work(repositoriesFor(tx))) } satisfies UnitOfWork,
    close: () => pool.end(),
  }
}
```

- `pool`, `db`, and `tx` never appear in the return value or in an exported type. `index.ts` does not re-export `client.ts`, `read-db.ts`, or `schema/`.
- `repositoriesFor` (internal) builds every repository on a `Database` or a transaction. `bindQueries` (internal) gives each query its `ReadDb`, so callers write `queries.listInvoices({ accountId, limit })`.

## The read-only handle (`read-db.ts`)

```ts
type Selects = 'select' | 'selectDistinct' | 'selectDistinctOn'
export type ReadDb = Pick<Database, Selects | '$count' | '$with' | 'query'> & {
  with(...ctes: Parameters<Database['with']>): Pick<ReturnType<Database['with']>, Selects>
}

export function toReadDb(db: Database): ReadDb {
  return {
    select: db.select.bind(db),
    selectDistinct: db.selectDistinct.bind(db),
    selectDistinctOn: db.selectDistinctOn.bind(db),
    $count: db.$count.bind(db),
    $with: db.$with,
    query: db.query,
    with: (...ctes) => {
      const w = db.with(...ctes)
      return { select: w.select, selectDistinct: w.selectDistinct, selectDistinctOn: w.selectDistinctOn }
    },
  }
}
```

- Build the handle as a real object, as above. A type cast would leave the write methods reachable at runtime.
- `with` is wrapped because `db.with(...)` returns a builder that also has `insert`, `update`, and `delete`.
- This is the complete list. Do not add `insert`, `update`, `delete`, `execute`, `transaction`, or anything else to `ReadDb`.

## Queries and repositories

- A query is `(db: ReadDb, params) => Promise<ReadModel>` in its own file in `queries/`. It imports `ReadDb`, tables, and operators, never `client.ts`.
- Queries select explicit columns and return a declared read-model type, not an inferred row type.
- Repositories map between rows and domain entities in one mapper per aggregate. `$inferSelect` and `$inferInsert` types stay inside this package.
- Use `.returning()` rather than a second read after a write.
- Never call `db.transaction` in a repository. The unit of work owns the transaction.
- Use the query builder. When raw SQL is needed, use the `sql` template tag so values are parameterized. Never build SQL by string concatenation, and never use `sql.raw` with input.

## Schema and migrations

- One file per table or closely related group in `schema/`. Define relations and indexes next to the table.
- After a schema change, run `drizzle-kit generate` and commit the generated SQL with the schema change.
- When a column or table was removed and another added, `drizzle-kit generate` stops and asks interactively whether it is a rename. It cannot answer itself in a non-interactive shell. Stop and ask the user to run it, or avoid the question by making the add and the drop two separate migrations.
- Read the generated SQL before committing. Never edit an applied migration. Never run `drizzle-kit push` against a shared or production database.

## Lint enforcement

Outside `packages/db`, ESLint reports these static imports. Keep the rule in place.

```js
'no-restricted-imports': ['error', { patterns: [
  { regex: '^(drizzle-orm|drizzle-kit|pg|postgres)(/|$)', message: 'Database access goes through @repo/db.' },
  { regex: '^@repo/db/|(^|/)packages/db(/|$)', message: 'Import @repo/db by name only.' },
] }]
```

- The patterns are anchored so local files such as `./utils/pg` are not rejected. `regex` needs ESLint 9 or later.
- Inside `packages/db`, the same rule on `src/queries/**` uses `{ regex: '(^|/)client(\\.[cm]?[jt]s)?$' }`, which bans the writable client at any depth (`../client`, `../../client`).
- The rule does not see `import()` or `require`. `concerns/data-access.md` says what covers those.

## Testing

- Repositories and queries have integration tests against real Postgres (a container, or PGlite for speed), with migrations applied. Each test file calls `createDataAccess` itself. Do not mock Drizzle.
