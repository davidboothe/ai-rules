# pg-boss

Applies to: the queue adapter in `packages/db/src/queue` and the handlers in `apps/worker`. Implements `concerns/background-jobs.md` with pg-boss. Read that file first.
Written against: pg-boss 12.40

## Where pg-boss is allowed

- Only `packages/db/src/queue` imports `pg-boss`, and only `packages/db` lists it in `package.json`. Add `pg-boss` to the restricted imports that lint applies outside `packages/db`.
- `createDataAccess` constructs and starts the `PgBoss` instance and stops it in `close`. Apps receive `jobs.queue` and `jobs.work` and never see the instance.
- pg-boss stores jobs in the application's Postgres database, in its own schema. Do not query or modify that schema by hand; go through the pg-boss API.

## Job definitions

- The adapter reads everything from the job definition in `packages/core/src/jobs`: queue name, payload schema, and options. No string literals for queue names.
- Create each queue explicitly at startup with `createQueue` before sending to it or working it.
- Set `retryLimit`, `retryDelay`, `retryBackoff`, `expireInSeconds`, and `deadLetter` per queue from the definition, not at each call site.

## Sending

- The adapter validates the payload against the schema, then calls `send`.
- For work that must not be duplicated, send with a `singletonKey` derived from the business identifier.
- To enqueue inside the unit of work's transaction, pass the transaction to `send`: `boss.send(name, data, { db: fromDrizzle(tx, sql) })`. `fromDrizzle` is exported by `pg-boss`; it has adapters for other query libraries too.
- Use pg-boss scheduling (`schedule`) for recurring jobs. Do not add a second cron mechanism.

## Working

Register one handler per queue, with `perJobResults: true`. The adapter turns each job's outcome into one entry of the array pg-boss expects:

| Outcome of the use case | `status` returned for that job | Effect |
| --- | --- | --- |
| Succeeded | `completed` | Job is done |
| Retryable failure | `failed` | Retried until `retryLimit` is used up, then dead-lettered |
| Permanent failure, or the payload fails validation | `deadletter` | Goes straight to the dead-letter queue; remaining retries are skipped |

- Catch errors per job and map them as above, so one bad job in a batch does not fail the others. An error thrown out of the handler fails and retries every job in the batch; a job left out of the returned array is failed and retried.
- Leave `batchSize` at its default of 1 unless a job type has a measured need for batching.
- Give every queue a `deadLetter` queue, and make sure something alerts on it.
- On shutdown call `stop({ graceful: true })` so in-flight jobs finish or are released.

## Testing

- Unit test use cases with the in-memory fake of `JobQueue` from `@repo/core/testing`, which records what was enqueued.
- One integration test per job type sends through real pg-boss and asserts the handler's effect.

Option names and defaults have changed between pg-boss major versions. If the installed version is not the one named at the top, check its type definitions before using an option; `perJobResults` in particular does not exist in older majors.
