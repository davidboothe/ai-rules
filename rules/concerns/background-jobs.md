# Background jobs

Applies to: enqueueing and processing background work. Builds on `core/architecture.md` and `concerns/data-access.md`. Queue-specific detail is in the tool file for your queue, listed in `AGENTS.md`.

## The shape

- Jobs are processed by `apps/worker`, a separate deployable. The web app only enqueues.
- A job handler is delivery code, the same as an HTTP handler: parse the payload, call one use case, report the outcome. No business logic in the handler. Like any delivery code it may read through a query; every decision and every write is in the use case.
- The worker reaches the database through `@repo/db`, exactly as the web app does. It has no data access of its own.
- Use cases enqueue through a port declared in `packages/core` (for example `JobQueue`). They never import the queue library.

## Where the pieces live

| Piece | Location |
| --- | --- |
| Job definitions: name constant, payload schema, retry options | `packages/core/src/jobs`, one file per job |
| `JobQueue` port | `packages/core`, next to the use cases that enqueue |
| Queue adapter: the only code that imports the queue library | `packages/db/src/queue` |
| Handlers | `apps/worker`, one file per job |

- `createDataAccess` (see `concerns/data-access.md`) returns the adapter as `jobs`: `jobs.queue` implements `JobQueue`, and `jobs.work(definition, handler)` registers a handler. `close` stops it. Apps never construct the queue client.
- The adapter is in `packages/db` because the web app and the worker both need it and apps cannot import each other, and because only that package can enqueue inside a database transaction.
- `unitOfWork.run` passes its callback a `JobQueue` bound to the same transaction as the repositories. When a write and an enqueue must succeed or fail together, enqueue through that one. If the queue cannot join a database transaction, say so; do not present two separate commits as atomic.

## Job contracts

- Each job has one definition shared by producer and consumer. No queue name or payload shape is written anywhere else.
- Validate the payload against the schema when enqueueing and again when processing.
- Payloads carry ids and small values, not whole records. The handler loads current state.
- A payload is a public contract. Jobs already in the queue were written with the old shape, so change payloads additively or version the job name.

## Handlers

- Handlers are idempotent. A job can run more than once; a second run must not double-charge, double-send, or corrupt state.
- Report every failure to the queue. Do not catch and swallow errors.
- Distinguish retryable failures (timeouts) from permanent ones (invalid data, a rule violation). Retry the first kind; fail the second kind without retry.
- An unexpected error counts as retryable.
- Set a timeout and retry limit per job type deliberately. Do not rely on library defaults.

## Testing

- Unit test the use case the handler calls. That is where the logic is.
- Integration test one enqueue-to-handled round trip per job type against a real queue.
