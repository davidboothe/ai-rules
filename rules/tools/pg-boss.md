# pg-boss

Applies to: the queue implementation used by `apps/worker`. Implements `concerns/background-jobs.md` with pg-boss. Read that file first.

## Where pg-boss is allowed

- Only the queue adapter and the worker's startup code import `pg-boss`. Use cases enqueue through the `JobQueue` port from `@repo/core`.
- pg-boss stores jobs in the application's Postgres database, in its own schema. Do not query or modify that schema by hand; go through the pg-boss API.

## Job definitions

- Each job type has a definition with its queue name, payload schema, and options. Producer and consumer both import it. No string literals for queue names.
- Create each queue explicitly at startup before sending to it or working it.
- Set retry limit, retry backoff, and expiration per queue in the definition, not at each call site.

## Sending

- The adapter validates the payload against the schema, then sends.
- For work that must not be duplicated, send with a deterministic key (singleton or id-based) derived from the business identifier.
- Use pg-boss scheduling for recurring jobs. Do not add a second cron mechanism.

## Working

- Register one handler per queue. The handler validates each payload, calls a use case, and lets errors propagate so pg-boss retries.
- Handlers may receive a batch. Process jobs so that one failure does not mark the others as failed.
- Configure a dead-letter queue for jobs that exhaust retries, and make sure something alerts on it.
- Stop the worker gracefully on shutdown so in-flight jobs finish or are released.

## Testing

- Unit test use cases with an in-memory fake of `JobQueue` that records what was enqueued.
- One integration test per job type sends through real pg-boss and asserts the handler's effect.

Check the installed pg-boss version's documentation before using an option; names and defaults have changed between major versions.
