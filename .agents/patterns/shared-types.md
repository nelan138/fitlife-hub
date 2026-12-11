# Shared API Types

- Use singular names for shared types, such as `Booking` or `BookingListItem`. Declare them with TypeScript `type` aliases.
- Define API request and response types in `shared/types/` for use by both backend and frontend code. Keep these types and the documented `input:` and `output:` aligned with what each endpoint accepts and returns.
- Derive types from the endpoint's payload. A response type can extend an entity with fields from joined query results when the endpoint returns those fields.

## Documentation

For every feature and whenever backend or frontend code changes, check the shared type documentation in `docs/shared-types.md`. Add or update the entries for any affected types, including changes to where a type is used.

Use one entry per shared type. Replace `Type` with the exact type name. List the tables that supply its data, its properties, and the backend and frontend call sites that use it.

```markdown
## Type
Tables involved:
Properties:
Used by: <backend route such as /some/api, frontend call site such as someStore.addAProp()>
```
