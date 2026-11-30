# Vue

Applies to: Vue single-file components and composables. Builds on `domains/web/architecture.md` and `domains/web/ui-components.md`.
Written against: Vue 3.5

## Components

- Use `<script setup lang="ts">` and the Composition API. No Options API, no mixins.
- Block order: `<script setup>`, `<template>`, `<style scoped>`.
- Declare props and emits with types: `defineProps<{ ... }>()` and `defineEmits<{ ... }>()`. Use `defineModel` for two-way bindings.
- Give props their defaults by destructuring: `const { size = 'md' } = defineProps<Props>()`. Do not combine destructuring with `withDefaults`; the compiler warns and turns reactive destructuring off.
- Props are read-only. To change parent state, emit an event.
- Get an element or child instance with `useTemplateRef('name')`, not a `ref` whose variable name has to match the template.
- Generate ids for `for`/`id` and ARIA pairs with `useId()`. It returns the same id on the server and the client.
- File names are PascalCase and multi-word: `InvoiceTable.vue`.
- Keep templates declarative. Move any expression longer than a simple condition into a `computed`.
- Every `v-for` has a stable `:key` from the data, never the index for lists that change.
- Do not use `v-html` with anything that is not sanitized.

## Reactivity

- Use `ref` for state; reach for `reactive` only for a cohesive object that is never reassigned or destructured.
- Derived state is a `computed`, not a `watch` that writes to another ref.
- Use `watch` for side effects only, and clean up what you start (timers, listeners, requests) with `onWatcherCleanup` or the watcher's `onCleanup` argument.
- Destructured props stay reactive: the compiler rewrites each use to `props.x`. Do not wrap them in `toRefs`. To hand one to `watch` or to a composable, pass a getter, `() => size`; passing the variable itself is a compile error for `watch` and `toRef` and a silent loss of reactivity elsewhere.
- Destructuring anything else that is reactive (a `reactive()` object, a store) does drop reactivity. Use `toRefs`, or the store's own helper.

## Composables

- Stateful logic that a component does not need to own goes in a composable named `useThing`, in its own file.
- A composable takes its inputs as arguments typed `MaybeRefOrGetter<T>`, reads them with `toValue()`, and returns refs and functions. It does not reach into a component.
- Composables are unit tested directly, without mounting a component where possible.

## State

- Start with local state, then props and events, then provide/inject for a subtree. Use a global store only for state that is truly app-wide.
- Never declare shared state as a module-level `ref` in code that runs on the server; it leaks between requests.
