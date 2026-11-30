# Architecture principles

Applies to: all code. Domain and framework files build on this one.

## The dependency rule

Code is organized in layers, and dependencies point inward only.

| Layer | Contains | May depend on |
| --- | --- | --- |
| Domain | Entities, value objects, business rules | Nothing |
| Application | Use cases, ports (interfaces for what a use case needs) | Domain |
| Infrastructure | Database, queues, email, third-party APIs; implements ports | Application, Domain |
| Delivery | HTTP handlers, UI, job handlers, CLI | Application; infrastructure's public API, to wire it up in the composition root and to call read-only queries |

- Domain and application code never import a framework, an ORM, or an HTTP library. This keeps the rules of the business testable without any of them.
- A use case asks for what it needs through a port it owns (`InvoiceRepository`, `Mailer`). Infrastructure implements the port.
- Wiring happens in one composition root per app. Nothing else constructs infrastructure.
- Delivery code reads for display through infrastructure's queries without a use case. Every write and every decision goes through a use case. `concerns/data-access.md` explains the two paths.

## Single responsibility

- One module, one reason to change. A file that validates input, applies a business rule, and writes to the database is three modules.
- One use case per file, named for what the user or system is doing: `create-invoice.ts`, not `invoice-service.ts`.
- When a function needs "and" to describe it, split it.

## The rest of SOLID, in practice

- Open/closed: add a new implementation of a port instead of adding a branch to an existing one.
- Liskov: every implementation of a port, including test fakes, honors the same contract. No `throw new Error('not implemented')`.
- Interface segregation: ports are small and shaped by the use case that needs them, not by what the database can do.
- Dependency inversion: pass dependencies in as arguments. No module-level singletons outside the composition root, no reaching for globals.

## Boundaries carry plain data

- Data crossing a layer boundary is a plain typed object. ORM rows, HTTP request objects, and framework reactive objects do not cross.
- Validate untrusted input once, at the delivery edge, and pass typed data inward.
- Expected failures (not found, rule violated) are typed results or domain errors that the delivery layer maps to a response. Do not throw HTTP errors from a use case.

## Do not over-build

- Add an abstraction when there is a second implementation or a test needs a seam, not before.
- Reads for display do not need a use case, a port, or a repository method. Add a query (`concerns/data-access.md`).
