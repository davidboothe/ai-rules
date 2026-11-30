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
| Queue adapter: the only code that imports the queue library | `packages/queue` |
| Handlers | `apps/worker`, one file per job |

- `packages/queue` exports one function, `createJobQueue(config)`. Each app's composition root calls it once. It returns `queue` (implements `JobQueue`), `work(definition, handler)` to register a handler, and `close`. Nothing it returns exposes the queue client.
- The queue has its own package because queueing and data access are separate responsibilities, and so the queue library can be replaced without touching `packages/db`. `packages/queue` and `packages/db` never import each other.
- Only `packages/queue` lists the queue library in its `package.json`, and lint bans importing it anywhere else, the same way the ORM is confined to `packages/db`.

## Writes and enqueues

The queue is not part of the database transaction, even when it stores its jobs in the same database.

- Enqueue after the write has committed, never inside `unitOfWork.run`. A job enqueued before the commit can run before its data exists, or run for a write that rolled back.
- If the enqueue fails after the commit, the job is lost. Where that is acceptable (the work can be re-triggered), let the error surface to the caller.
- Where it is not acceptable, use an outbox: inside the unit of work, save a pending-job record through a repository; the worker reads pending records, enqueues them, and marks them sent. The outbox table and its repository live in `packages/db`.
- An outbox can enqueue the same job twice. Handlers are idempotent, so that is safe.
- Never pass a database handle or transaction to `packages/queue` to get atomicity. That exports the handle `concerns/data-access.md` forbids.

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
