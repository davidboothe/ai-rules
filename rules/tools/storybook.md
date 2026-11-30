# Storybook

Applies to: component stories. Implements `domains/web/ui-components.md` with Storybook. Read that file first.
Written against: Storybook 10.6 with the `@storybook/vue3-vite` framework

## Files

- `InvoiceTable.vue` has `InvoiceTable.stories.ts` in the same folder.
- Use Component Story Format 3 with types: a default `meta` export that `satisfies Meta<typeof Component>`, and named `StoryObj` exports.

```ts
import type { Meta, StoryObj } from '@storybook/vue3-vite'
import { expect, userEvent } from 'storybook/test'
import InvoiceTable from './InvoiceTable.vue'
import { someInvoices } from './invoice.factory'

const meta = { component: InvoiceTable } satisfies Meta<typeof InvoiceTable>
export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = { args: { invoices: someInvoices } }
export const Empty: Story = { args: { invoices: [] } }
export const Loading: Story = { args: { invoices: [], loading: true } }
export const OpensDetail: Story = {
  args: { invoices: someInvoices },
  play: async ({ canvas }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Open' }))
    await expect(canvas.getByRole('dialog')).toBeVisible()
  },
}
```

- Types come from the framework package, test utilities from `storybook/test`. Do not import from `@storybook/vue3` or `@storybook/test`.

## Stories

- One named story per state listed in `domains/web/ui-components.md`. Name stories for the state: `Empty`, `LongTitle`, `Error`.
- Drive stories with `args`. Avoid custom render functions unless the component needs surrounding layout.
- Build mock data with shared factory functions so stories and unit tests use the same shapes.
- Stories never reach the network. If a component needs fetched data, it is a container; write the story for the presentational component it wraps.
- Global needs (router, i18n, theme) are provided once by decorators in the Storybook preview config, not per story.

## Interaction tests

- Put interaction tests in the story's `play` function, as above: query `canvas` by role and label, act with `userEvent`, and `await` an explicit `expect`.
- Stories run as tests in CI. A story that fails to render is a failing test.

## When changing a component

- New prop, variant, or state: add or update a story in the same change.
- Run the story tests for the package before finishing.
