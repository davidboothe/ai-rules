# Nuxt

Applies to: the Nuxt 4 app in `apps/web`. Builds on `frameworks/vue.md`, `domains/web/architecture.md`, and `concerns/data-access.md`. Data fetching and server rendering are in `frameworks/nuxt-data-fetching.md`.
Written against: Nuxt 4.7 (Nitro 2 with h3 1). Nuxt 3 habits that changed in 4 are called out as "Not".

## Where code goes

Paths are relative to `apps/web`. The Vue app lives in `app/`; `server/`, `shared/`, and `public/` sit next to it, not inside it.

| Location | Contains |
| --- | --- |
| `app/app.vue`, `app/error.vue` | Root component and error page. |
| `app/pages/` | Route components. Fetch data, compose feature components. Little markup of their own. |
| `app/layouts/`, `app/middleware/`, `app/plugins/` | Layouts, route middleware, Vue plugins. |
| `app/components/` | Components specific to this app. Shared ones live in `@repo/ui`. |
| `app/composables/`, `app/utils/` | Client-side stateful logic and data-fetching wrappers; pure helpers. |
| `shared/` | Plain TypeScript used by both `app/` and `server/`: request and response types and their schemas. |
| `server/api/`, `server/routes/` | HTTP handlers. Thin adapters only. |
| `server/middleware/` | Cross-cutting request concerns: session, logging. |
| `server/composition.ts` | The composition root: calls `createDataAccess` and `createJobQueue` once each and builds use cases from `@repo/core`. |
| `public/`, `nuxt.config.ts` | Static files served as they are; configuration. |

- Not `apps/web/pages` or `apps/web/components`. If `app/` is missing Nuxt falls back to the Nuxt 3 layout, so a root-level folder is a sign something is wrong. Do not add one.
- `~` and `@` resolve to `app/`. `~~` and `@@` resolve to `apps/web`. `#shared` is `shared/`, `#server` is `server/`. Not `~/server/...`: that path is `app/server` and does not exist.
- Code in `shared/` imports nothing from Vue, Nuxt, Nitro, `~`, or `#imports`, because it is bundled into both sides. Typecheck does not catch a violation.
- Business logic does not live in this app. Use cases are in `@repo/core`; data access is in `@repo/db`.

File-based conventions still apply: pages, layouts, middleware, plugins, and server routes are discovered by location. That is routing, not auto-importing.

## Explicit imports only

Auto-imports are turned off. Every identifier a file uses has an import at the top, so a reader (or an agent) can see where it comes from without knowing Nuxt's scan rules.

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  imports: { autoImport: false },
  components: { dirs: [] },
  typescript: { tsConfig: { vueCompilerOptions: { checkUnknownComponents: true } } },
})
```

| What | Import from |
| --- | --- |
| Vue APIs | `vue`: `import { ref, computed } from 'vue'` |
| Nuxt composables and utilities, in `app/` | `#imports`: `import { useFetch, useRoute, navigateTo, definePageMeta } from '#imports'` |
| Nuxt's and modules' components | `#components`: `import { NuxtLink, NuxtPage, NuxtLayout, ClientOnly } from '#components'` |
| Your components, composables, utilities | Their path: `~/components/InvoiceTable.vue`, `~/composables/use-invoices`, `#shared/invoice` |
| h3 utilities, in `server/` | `h3`: `import { defineEventHandler, readValidatedBody, createError } from 'h3'` |
| Nitro utilities, in `server/` | `nitropack/runtime`: `import { useRuntimeConfig, useStorage } from 'nitropack/runtime'` |

- Not `#imports` in `server/`. Typed `$fetch` pulls each handler's types into the app's TypeScript project, where `#imports` means the app's imports, so the handler stops type-checking there.
- Do not add `h3` or `nitropack` to `package.json`. Nuxt supplies the versions it was built with and maps both names to them; a separately installed `h3` can be a different major.
- No import is needed for Vue compiler macros (`defineProps`, `defineEmits`, `defineModel`), for the global `$fetch`, or for `defineNuxtConfig` in `nuxt.config.ts`.
- Do not re-enable auto-imports, globally or per directory, to fix a missing import. Add the import.

## TypeScript projects

- Nuxt generates one TypeScript project per context in `.nuxt/`: `tsconfig.app.json` (`app/`), `tsconfig.server.json` (`server/`), `tsconfig.shared.json` (`shared/`), `tsconfig.node.json` (`nuxt.config.ts`, `modules/`). `apps/web/tsconfig.json` contains only `"files": []` and a `references` entry for each. Not `"extends": "./.nuxt/tsconfig.json"`.
- Change compiler options in `nuxt.config.ts`: `typescript.tsConfig` for all projects, or `appTsConfig`, `serverTsConfig`, `sharedTsConfig`, `nodeTsConfig` for one. Never edit files in `.nuxt/`, and do not add `compilerOptions` to `apps/web/tsconfig.json`.
- A file is checked with the globals of its own project: `window` and `document` are type errors in `server/`. They are not in `shared/`, so keeping browser code out of it is on you.

## Server handlers

- Follow the four steps in `domains/web/architecture.md`: authorize, validate, call one use case or query, map the result.
- Validate with the validated readers (`readValidatedBody`, `getValidatedQuery`, `getValidatedRouterParams`) and a schema from `shared/`. Do not use unvalidated input.
- Get use cases and queries from `#server/composition`. Never import an ORM or database driver here.
- Declare the handler's return type with a response type from `shared/`. `$fetch` and `useFetch` infer the client's type from it, so it is the API contract.
- Do not run long work inside a request. Enqueue a job through a use case; the worker runs it.
- Fail with `createError({ status, statusText })`. Not `statusCode`/`statusMessage`, which Nuxt 4 marks deprecated. Domain errors are mapped in one shared helper.

## Configuration

- Read configuration with `useRuntimeConfig()`; in a server handler pass the event, `useRuntimeConfig(event)`. No `process.env` outside `nuxt.config.ts`.
- Only values under `runtimeConfig.public` reach the browser. Secrets stay at the top level of `runtimeConfig`.
- `server/composition.ts` reads its configuration the same way and is the one module that holds a module-level instance.

## Verify

After changing this app, run its typecheck (`nuxt typecheck`, which builds all four projects). What it catches:

- A missing import of a composable or utility, in `app/` and in `server/`: yes, the name is undefined.
- An unimported component of yours in a template: yes, but only because of `checkUnknownComponents` above. Keep that option.
- An unimported Nuxt or module component (`NuxtLink`, `ClientOnly`): no. They stay globally registered, so it still works; import them anyway for the reader.
