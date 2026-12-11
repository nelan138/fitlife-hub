# Backend API Pattern

## Route Naming and Hierarchy

- Implement request handlers in `server/api/`. For database operations, call the stored procedures defined by the `.sql` scripts in `server/sql/procedures/`. Use the schema and interfaces specified in `.agents/context/*.sql`.
- Name new stored procedures and their parameters in Vietnamese without diacritics. Use the `sp_` prefix and match each SQL filename to its procedure name.
- Group route files by resource. Use plural nouns for collections, lowercase URL segments, and hyphens in multiword segments. Use the same resource URL for standard operations and let the HTTP method identify the operation.
- Use one handler file per method and path. Use `index.<method>.ts` for a folder's own route and named dynamic segments such as `[projectId]` for resource IDs.
- Keep paths shallow. Nest a collection when its parent defines the scope, such as `/api/projects/:projectId/tasks`. Use a direct item path when its ID identifies it independently. Use query parameters for filters.
- Reserve verb segments such as `/api/orders/:orderId/cancel` for operations that standard resource methods do not express clearly.

Read the [shared API type pattern](../shared-types.md) when defining or changing request and response types.

## Endpoint Documentation

Document every API endpoint in `docs/backend/api.md` and update its entry whenever the endpoint changes. Replace `api` with the endpoint path in this template.

```markdown
## api
method:
input:
output:
error on:
```
