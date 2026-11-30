# Vue

Applies to: Vue single-file components and composables. Builds on `domains/web/architecture.md` and `domains/web/ui-components.md`.

## Components

- Use `<script setup lang="ts">` and the Composition API. No Options API, no mixins.
- Block order: `<script setup>`, `<template>`, `<style scoped>`.
- Declare props and emits with types: `defineProps<{ ... }>()` and `defineEmits<{ ... }>()`. Use `defineModel` for two-way bindings.
- Props are read-only. To change parent state, emit an event.
- File names are PascalCase and multi-word: `InvoiceTable.vue`.
- Keep templates declarative. Move any expression longer than a simple condition into a `computed`.
- Every `v-for` has a stable `:key` from the data, never the index for lists that change.
- Do not use `v-html` with anything that is not sanitized.

## Reactivity

- Use `ref` for state; reach for `reactive` only for a cohesive object that is never reassigned or destructured.
- Derived state is a `computed`, not a `watch` that writes to another ref.
- Use `watch` for side effects only, and clean up what you start (timers, listeners, subscriptions).
- Do not destructure reactive objects or props without `toRefs`/`toRef`; it drops reactivity.

## Composables

- Stateful logic that a component does not need to own goes in a composable named `useThing`, in its own file.
- A composable takes its inputs as arguments (refs or getters) and returns refs and functions. It does not reach into a component.
- Composables are unit tested directly, without mounting a component where possible.

## State

- Start with local state, then props and events, then provide/inject for a subtree. Use a global store only for state that is truly app-wide.
- Never declare shared state as a module-level `ref` in code that runs on the server; it leaks between requests.
