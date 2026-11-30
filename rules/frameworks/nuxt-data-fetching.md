# Nuxt data fetching and server rendering

Applies to: pages, components, and composables in `apps/web/app`. Builds on `frameworks/nuxt.md` and `domains/web/architecture.md`.
Written against: Nuxt 4.7. Nuxt 3 habits that changed in 4 are called out as "Not".

## Which call to use

- Fetch in pages or composables with `useFetch` or `useAsyncData`, so data is rendered on the server and not fetched again on hydration.
- Use `$fetch` directly only for user-triggered actions (form submits, button clicks). A bare `$fetch` in setup runs on the server and again in the browser.
- Call the app's own API by path (`useFetch('/api/invoices')`). The response type is inferred from the handler; do not restate it with a generic.

## What the composables return

| Returned | Behavior in Nuxt 4 |
| --- | --- |
| `data` | A shallow ref, `undefined` until the fetch succeeds. Not `null`. |
| `error` | `undefined` when there is no error. Not `null`. |
| `status` | `'idle'`, `'pending'`, `'success'`, or `'error'`. `'idle'` means the fetch has not started (`immediate: false`). |
| `pending` | `true` only while `status` is `'pending'`. It is `false` before a fetch that has not started. |
| `refresh`, `execute`, `clear` | Refetch, run a deferred fetch, reset to the initial state. |

- Render from `status`, and handle all of its values plus the empty result: loading, error, empty, success. Not `v-if="pending"` alone, which shows nothing-loaded as loaded.
- Compare with `=== undefined` or use optional chaining. Not `=== null`.
- `data` is shallow: changing a nested property does not re-render. Replace the value (`data.value = { ...data.value, name }`), or pass `deep: true` for the one call that needs deep reactivity.
- Give `data` a starting value with the `default` option (`default: () => []`) rather than patching `undefined` in the template.

## Keys

- Give every `useAsyncData` an explicit key that is unique to the data it loads, including its parameters: `` `invoice:${id}` ``. `useFetch` derives its key from the URL and options.
- Every call with the same key shares one `data`, `error`, and `status`. That is the supported way for two components to read the same data without two requests.
- Calls that share a key must use the same handler and the same `transform`, `pick`, `getCachedData`, `default`, and `deep` options. Nuxt warns in development when they differ. Put the call in one composable and use that everywhere instead of repeating it.
- A key may be a ref or getter; the fetch runs again when it changes. Use that, or the `watch` option, instead of calling `refresh` from a watcher of your own.
- Cached data for a key is dropped when the last component using it unmounts. Do not read it later with `useNuxtData` and expect it to be there.

## Server rendering safety

- No `window`, `document`, or `localStorage` at the top level of setup. Use `onMounted`, an `import.meta.client` check, or wrap the markup in `<ClientOnly>` (imported from `#components`).
- Shared state uses `useState` or a store, never a module-level `ref`. Module state is shared across requests on the server.
- Output must be the same on server and client for the first render. No `Date.now()` or random values in templates; for element ids use `useId()` (see `frameworks/vue.md`).
- Values returned from `useAsyncData` and `useState` are serialized into the page. Return plain data: no class instances, functions, or secrets.
