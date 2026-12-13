export default defineAppConfig({
  ui: {
    input: {
      slots: {
        root: 'min-w-0 w-full',
        base: 'min-h-11 min-w-0 rounded-xl'
      }
    },
    select: {
      slots: {
        base: 'min-h-11 min-w-0 w-full rounded-xl',
        itemLabel: 'whitespace-normal wrap-anywhere'
      }
    },
    selectMenu: {
      slots: {
        base: 'min-h-11 min-w-0 w-full rounded-xl',
        itemLabel: 'whitespace-normal wrap-anywhere'
      }
    },
    button: {
      slots: {
        base: 'min-h-11 rounded-full',
        label: 'whitespace-normal wrap-anywhere'
      },
      compoundVariants: [
        { color: 'neutral', variant: 'solid', class: 'justify-center bg-ink px-5 font-semibold text-white hover:bg-ink/85' },
        { color: 'neutral', variant: 'outline', class: 'justify-center bg-default px-5 font-semibold text-highlighted hover:bg-elevated' }
      ]
    },
    colors: {
      primary: 'violet',
      neutral: 'zinc'
    }
  }
})
