# Background jobs

Applies to: enqueueing and processing background work. Builds on `core/architecture.md` and `concerns/data-access.md`.

## The shape

- Jobs are processed by `apps/worker`, a separate deployable. The web app only enqueues.
- A job handler is delivery code, the same as an HTTP handler: parse the payload, call a use case, report the outcome. No business logic in the handler.
- The worker reaches the database through `@repo/db`, exactly as the web app does. It has no data access of its own.
- Use cases enqueue through a port declared in `packages/core` (for example `JobQueue`). They never import the queue library.

## Job contracts

- Each job has one definition shared by producer and consumer: a name constant and a payload schema. Keep them in one place that both apps import.
- Validate the payload against the schema when enqueueing and again when processing.
- Payloads carry ids and small values, not whole records. The handler loads current state.
- A payload is a public contract. Jobs already in the queue were written with the old shape, so change payloads additively or version the job name.

## Handlers

- Handlers are idempotent. A job can run more than once; a second run must not double-charge, double-send, or corrupt state.
- Throw to signal failure so the queue retries. Do not catch and swallow errors.
- Distinguish retryable failures (timeouts) from permanent ones (invalid data); fail permanent ones without retry.
- Set a timeout and retry limit per job type deliberately. Do not rely on library defaults.
- When a write and an enqueue must succeed or fail together, do both in the same database transaction if the queue supports it.

## Testing

- Unit test the use case the handler calls. That is where the logic is.
- Integration test one enqueue-to-handled round trip per job type against a real queue.
