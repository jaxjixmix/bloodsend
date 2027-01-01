This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Project

BloodSend — a Bruno-compatible API client in Blood (clean-room rewrite of Bruno's core; `.bru` collections).

- `request.blood` — `.http` parser, vars/env, prepare (query/form/body encoding)
- `bru.blood` — Bruno `.bru` parser, request converter, collection/walker, env vars, multipart, assertions/scripts parse
- `client.blood` — HTTP execution via `pkg/http`, OAuth2 token fetch (`prepare_with_auth`), stub-tested
- `assertions.blood` — Bruno `assert` evaluator (status/body/json path/headers; operators)
- `scripting.blood` — JS pre/post scripts through optional Node.js shim
- `envproc.blood` — `{{process.env.NAME}}` resolution
- `history.blood`, `report.blood` — history JSONL/replay/diff; run reporter JSON
- `imports.blood`, `exporting.blood` — curl/Postman/Insomnia/OpenAPI import; curl/Postman export
- `look.blood`, `gui.blood` — native UI + Bloody (default)/Neutral themes
- `mcpserver.blood` — MCP stdio server (6 tools)
- `main.blood` — CLI verbs: list, send, run, ui, history, secret, import, export, mcp
- `examples/bruno-demo/` — Bruno-format demo collection; `examples/demo.http` — legacy
- `docs/` — picks, research brief, provenance, size-memory

## Commands

- `blood test` — unit tests (46)
- `blood check` / `blood lint`
- `blood build -o ./bloodsend` — build the CLI
- `./bloodsend list examples/bruno-demo`
- `./bloodsend send examples/bruno-demo "create thing" --env Public --verbose`
- `./bloodsend run examples/bruno-demo --env Public`

## Rules of thumb

- `blood pkg search <kw>` and `blood map --sig '<ns>.*'` before adding helpers.
- Manifest: `http`, `tls.awslc` (FFI), `regex`, `mcp`, `mcp.stdio`, `ui` (FFI+callback), `ui.app`, `ui.tokens`, `ui.desktop` (FFI) with grants in `package.blood`; run `blood pkg lock` after dependency changes.
- HTTP transport needs `http.Client.Reactor` with `allow_http`/`allow_private_ips` for local APIs; `http.Client.Host`/`ClientFetch` are fail-closed and reject localhost.
- Errors in `request`/`bru`/`client` are `pub struct Error { message: str }`; CLI catches and prints them.
- No derived `Clone` in Blood; use `request.clone(req)` and local copy helpers.
- `.bru` closing delimiters must be at column 0; indented `}` lines are content.
- `blood guide`, `pkg/http/README.md`, `pkg/ui/README.md` (for the upcoming GUI).
