# API Contract Patterns

Shared conventions for API communication between backend and frontend.

<api_contracts>
  ALL app routes return { data: ... }. The Android app unwraps it itself.

  Backend: c.json({ data: posts })
  Android (Kotlin, off the main thread):
    val body = connection.inputStream.bufferedReader().use { it.readText() }
    val posts = JSONObject(body).getJSONArray("data")   // or getJSONObject("data")

  Exceptions (no envelope):
  - /api/auth/* (Better Auth owns response)
  - 204 No Content
  - Non-JSON responses (read the stream directly)

  Done gate: backend typecheck + the flow checked on the emulator (android-ensure, then
  android-screenshot-and-element-tree / android-use) before the task is complete.
</api_contracts>

<response_envelope>
  All app routes: c.json({ data: value })
  Errors: c.json({ error: { message, code } }, 4xx)

  cURL test: curl $BACKEND_URL/api/posts → { "data": [...] }
</response_envelope>

<auth_cors>
  Better Auth trustedOrigins (string wildcards):
  ["http://localhost:*", "http://127.0.0.1:*", "https://*.dev.vibecode.run", "https://*.vibecode.run", "https://*.vibecodeapp.com", "https://*.vibecode.dev", "https://vibecode.dev"]

  WRONG: RegExp objects or returning boolean - crashes origin trust.
  RIGHT: String array with * wildcards.

  CORS middleware (separate from trustedOrigins): echo specific origin, not "*".
  Browsers reject "*" with credentials: "include".
</auth_cors>

<prisma_strategy>
  Dev/preview: bunx prisma db push only for the sandbox's own SQLite file.
  Hosted databases may hold another app's data: never db push or reset automatically.
  Automatic external changes support PostgreSQL only. Other providers skip schema sync;
  explain the proposed changes and ask the user before applying any schema change manually.
  On PostgreSQL, run prisma migrate diff --from-schema-datasource prisma/schema.prisma --to-schema-datamodel prisma/schema.prisma --script.
  Read every statement. Apply it with prisma db execute only if all changes add tables, columns, indexes or enum values.
  Keep existing fields and add new ones instead of renaming or changing their types. Ask the user before any destructive change.
  Production without prisma/migrations: publishing updates the database from schema.prisma by itself.
  Do not create prisma/migrations or run prisma migrate dev unless the user asks for migrations.
  If the project already uses migrations, production applies only those files, so add one for every schema change.

  Startup issue: With schema.prisma present, a missing or ungenerated Prisma client makes /health return 503 {status:"unavailable"}.
  Fix: bunx prisma generate && restart backend
  The start script auto-runs prisma generate if schema.prisma exists.
</prisma_strategy>

<api_typing>
  Type inner value only:
  ✅ api.get<Post[]>('/api/posts')
  ❌ api.get<{ data: Post[] }>()
  ❌ api.get<{ posts: Post[] }>()

  "Cannot read properties of undefined" = wrong type shape.
</api_typing>
