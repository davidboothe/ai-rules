# Nuxt

Applies to: the Nuxt app in `apps/web`. Builds on `frameworks/vue.md`, `domains/web/architecture.md`, and `concerns/data-access.md`.

## Explicit imports only

Auto-imports are turned off. Every identifier a file uses has an import at the top, so a reader (or an agent) can see where it comes from without knowing Nuxt's scan rules.

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  imports: { autoImport: false },
  components: { dirs: [] },
})
```

- Vue APIs come from `vue`: `import { ref, computed } from 'vue'`.
- Nuxt composables and utilities come from `#imports`: `import { useFetch, useRoute, navigateTo } from '#imports'`.
- Components are imported by path: `import InvoiceTable from '~/components/InvoiceTable.vue'`.
- Your own composables and utilities are imported by path, not through `#imports`.
- In `server/`, import handler utilities from `h3` and Nuxt server utilities from `#imports`.
- Do not re-enable auto-imports, globally or per directory, to fix a missing import. Add the import.

File-based conventions still apply: pages, layouts, middleware, plugins, and server routes are discovered by location. That is routing, not auto-importing.

## Where code goes

| Location | Contains |
| --- | --- |
| `pages/` | Route components. Fetch data, compose feature components. Little markup of their own. |
| `components/` | Components specific to this app. Shared ones live in `@repo/ui`. |
| `composables/` | Client-side stateful logic and data-fetching wrappers. |
| `server/api/`, `server/routes/` | HTTP handlers. Thin adapters only. |
| `server/composition.ts` | The composition root: builds use cases from `@repo/core` with implementations from `@repo/db`. |
| `server/middleware/` | Cross-cutting request concerns: session, logging. |

Business logic does not live in this app. Use cases are in `@repo/core`; data access is in `@repo/db`.

## Server handlers

- Follow the four steps in `domains/web/architecture.md`: authorize, validate, call one use case or query, map the result.
- Validate with the validated readers (`readValidatedBody`, `getValidatedQuery`, `getValidatedRouterParams`) and a schema. Do not use unvalidated input.
- Never import an ORM or database driver here. Call `@repo/db` repositories through use cases, or `@repo/db` queries for reads.
- Do not enqueue or run long work inside a request. Enqueue a job; the worker runs it.
- Fail with `createError({ statusCode, statusMessage })`. Domain errors are mapped in one shared helper.

## Data fetching

- Fetch in pages or composables with `useFetch` or `useAsyncData` so data is rendered on the server and not refetched on hydration.
- Use `$fetch` directly only for user-triggered actions (form submits, button clicks).
- Give `useAsyncData` an explicit, unique key.
- Handle `status` and `error` from every fetch. Render loading, empty, and error states.

## Server rendering safety

- No `window`, `document`, or `localStorage` at the top level of setup. Use `onMounted` or `<ClientOnly>`.
- Shared state uses `useState` or a store, never a module-level `ref`. Module state is shared across requests on the server.
- Output must be the same on server and client for the first render. No `Date.now()` or random values in templates.

## Configuration

- Read configuration with `useRuntimeConfig()`. No `process.env` outside `nuxt.config.ts`.
- Only values under `runtimeConfig.public` reach the browser. Secrets stay at the top level of `runtimeConfig`.

## Verify

After changing this app, run its typecheck. With auto-imports off, a missing import is a type error, so typecheck is the fastest signal.
