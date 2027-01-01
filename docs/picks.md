# Pick: API client (Yaak / Bruno-style) in Blood

Selected from the 2027-01-01 candidate brief ([`docs/research/blood-rewrite-candidates.md`](research/blood-rewrite-candidates.md)).

## Why this pick

- **Zero Blood API clients at flagship scale.** The Blood ecosystem has HTTP/gRPC/WebSocket *libraries* but no API client app.
- **Source references are proven, MIT-licensed, and specific:** Yaak (19.7k★, MIT, Rust/Tauri/React; REST/GraphQL/SSE/WebSocket/gRPC, imports, offline-first) and Bruno (49.1k★, MIT, Git-friendly file collections).
- **Blood already has the hard parts:** `http` (HTTP/1.1, HTTP/2, SSE, WebSocket), `grpc`, `jsonrpc`, `tls.awslc`, `ui` (native + WASM), `mcp`, `json`, `sqlite`.
- **The Bleed pattern fits:** local-first plain files, one codebase for native + WASM, CLI + MCP for agents, fast single binary.
- **Fastest path to a real product.** The core is small enough to ship a daily-usable CLI in days and grow into a GUI, unlike XL bets (video/notation) that need months before first payoff.

## Current build (`0.1.0`, CLI MVP)

- `.http` collection parser: named requests (`### name`), headers, body, `@var = value`, `{{var}}` substitution.
- Env files + `--var` overrides; strict missing-variable errors.
- `bolus list`, `bolus send`, `--env`, `--var`, `--verbose`; JSON pretty-print; status + timing.
- Real HTTPS (AWS-LC) and local `http://`/private IPs (dev-friendly).
- 10 tests; `blood check`, `blood lint` clean except one intentional swallow in `out()` for write failures.

## Next steps

1. Native UI (`ui`, `ui.app`): sidebar + request editor + response viewer.
2. History and saved responses (JSONL/SQLite), replay/diff.
3. Auth helpers and Keychain secrets; `.env` gitignore defaults.
4. GraphQL / WebSocket / SSE; curl/OpenAPI/Bruno import.
5. MCP server (`bolus mcp`) and agent-native scripting/assertions.

## Competitive notes to keep in mind

- Yaak: 19,721★, MIT, Rust/Tauri/React; REST, GraphQL, gRPC, WebSocket, SSE; imports Postman/Insomnia/OpenAPI/Swagger/curl; offline-first, no telemetry.
- Bruno: 49,132★, MIT, JS; file-based Git-friendly collections.
- Differentiation for Bolus: native Blood binary + WASM web build, agent-native (MCP/CLI), plain `.http` files by default, and zero Electron/Tauri runtime.
