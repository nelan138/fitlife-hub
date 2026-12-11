export default defineAppConfig({
  ui: {
    button: {
      compoundVariants: [
        { color: 'neutral', variant: 'solid', class: 'min-h-11 justify-center rounded-full bg-ink px-5 font-semibold text-white hover:bg-ink/85' },
        { color: 'neutral', variant: 'outline', class: 'min-h-11 justify-center rounded-full bg-default px-5 font-semibold text-highlighted hover:bg-elevated' }
      ]
    },
    colors: {
      primary: 'violet',
      neutral: 'zinc'
    }
  }
})
