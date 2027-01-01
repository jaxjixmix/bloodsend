# Pick: Bruno API client, rewritten in Blood

Selected from the 2027-01-01 candidate brief ([`docs/research/blood-rewrite-candidates.md`](research/blood-rewrite-candidates.md)).

## Why this pick

- **Zero Blood API clients at flagship scale.** The Blood ecosystem has HTTP/gRPC/WebSocket *libraries* but no API client app.
- **Bruno is the right source app:** 49.1k★, MIT, Git-friendly file collections (`.bru`), offline-only, local-first. Ideal for the Bleed pattern: plain files, one native + WASM codebase, CLI + MCP for agents.
- **Bleed-style fit:** every request is a plain `.bru` file you can diff and commit; the parser/converter is testable pure logic; the GUI is a natural follow-up.
- **Blood already has the hard parts:** `http` (HTTP/1.1, HTTP/2, SSE, WebSocket), `grpc`, `jsonrpc`, `tls.awslc`, `ui` (native + WASM), `mcp`, `json`, `sqlite`.

## Current build (`0.2.0`, CLI MVP)

- **Bruno collection loading:** walk a collection directory (or read one `.bru` file), parse `.bru` blocks (`meta`, method blocks, `headers`, `params:query`, `auth:bearer/basic`, `body:json/text/xml/sparql/form-urlencoded`, `collection.bru`, `environments/*.bru`), convert to a Blood request.
- **Bruno CLI-like commands:** `bloodsend list`, `bloodsend send` (single request by name/path/number), `bloodsend run` (all requests), `--env NAME|FILE`, `--var KEY=VALUE`, `--verbose`.
- **Variable substitution + encoding:** `{{var}}` in URL/headers/query/body; query params URL-encoded after substitution; env/collection/request/CLI precedence.
- **Legacy support:** simple `.http` collections and `KEY=VALUE` env files still work.
- **Transport:** HTTPS via `tls.awslc`; local `http://` + private IPs allowed for dev APIs.
- **17 tests** across `.bru` parsing/conversion, env vars, `.http` parsing, substitution/encoding, stub HTTP execution.

Verified against real HTTP services: GitHub API GET (200), httpbin POST with env/collection vars + query + body (200, echoed correctly), httpbin `Authorization: Bearer` (200), collection `run` (3/3).

## Next steps

1. Native UI (`ui`, `ui.app`): collection sidebar + request editor + response viewer.
2. Bruno parity: OAuth2/API-key auth, path params, multipart/file bodies, GraphQL, `folder.bru`, `seq` ordering, `process.env`.
3. Scripting/assertions (JS sandbox) and CI-friendly output.
4. History + saved responses + Keychain secrets.
5. MCP server (`bloodsend mcp`).
