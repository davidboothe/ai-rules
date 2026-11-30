# Web app architecture

Applies to: web applications. Builds on `core/architecture.md` and `core/monorepo.md`. Framework files refine this.

## The server side is a thin adapter

An HTTP handler does four things and nothing else:

1. Authenticate and authorize the caller.
2. Validate the input with a schema.
3. Call one use case (for a command) or one query (for a read).
4. Map the result or domain error to an HTTP response.

- No business rules, no ORM calls, and no multi-step orchestration in handlers.
- Handlers get use cases from the app's composition root. They do not construct repositories.
- Map domain errors to status codes in one shared place, not per handler.

## API contracts

- Request and response shapes are explicit types with schemas. Never return a database row or a domain entity directly; map to a response type.
- Never trust the client for identity or ownership. Take the user from the session and scope every read and write by it.
- List endpoints paginate. No unbounded result sets.

## The client side

- Split components into two kinds. Presentational components take props and emit events. Container components (pages, feature roots) fetch data and hold state.
- Data fetching lives in pages or composables/hooks, never in presentational components.
- Business rules are not duplicated in the UI. Client-side validation is for user experience; the server is the authority.
- Handle every state of a request: loading, empty, error, and success.

## Configuration and secrets

- Read configuration through the framework's runtime config, in one typed module. No scattered `process.env` reads.
- Secrets never reach client bundles. Anything exposed to the browser is named as public on purpose.

## Accessibility and quality baseline

- Use semantic elements first (`button`, `a`, `label`, `nav`). Interactive elements are keyboard reachable and have an accessible name.
- Forms have labels, show validation errors next to the field, and preserve input on failure.
