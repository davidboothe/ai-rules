# UI components

Applies to: custom UI components. Builds on `domains/web/architecture.md`. Tool detail is in the tool file for your story tool, listed in `AGENTS.md`.

## Component design

- One component, one job. Split when a component grows a second responsibility or a boolean prop that switches between two layouts.
- Presentational components are pure: props in, events out. No data fetching, routing, or global store access. This is what makes them testable in isolation.
- Props are typed and minimal. Prefer a few specific props over one large config object.
- Reusable components live in `packages/ui`. A component used by one feature stays with that feature until a second consumer appears.
- Use the design tokens (colors, spacing, type scale). No hard-coded values.

## Every custom component has stories

A story file is required for each presentational component, in the same folder. Stories are how a developer reviews the component and how its edge cases are tested.

Cover each state that applies:

- Default
- Each variant and size
- Loading
- Empty
- Error
- Disabled or read-only
- Extremes: very long text, missing optional data, large counts, narrow container

Rules:

- Stories use mocked props only. No network calls or real backends.
- Interactive behavior (open, select, submit) has an interaction test in the story.
- When you change a component's props or states, update its stories in the same change.

## Testing split

- Stories with interaction tests cover rendering and interaction.
- Logic extracted into composables/hooks or plain functions is unit tested directly.
- Do not write an e2e test for something a story can prove.
