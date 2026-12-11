# Frontend Store Pattern

- Use Pinia for shared frontend state. Stores connect the frontend to the backend and make API calls from store actions.
- Owning pages or parent components call store methods and pass prepared data and state to child components through props.
- Keep store actions focused on API calls and shared state updates. Use [route middleware](pages.md#route-access) for page access. Owning pages or components check any action-specific frontend role requirements before calling a store action.

## Store Documentation

When creating or updating a store, add or update its entry in `docs/frontend/stores.md`. Use the exact store name as the heading. List its state fields and document each method with its parameters and return value.

```markdown
## name

states:

methods:
1. someFunction(params): output;
```
