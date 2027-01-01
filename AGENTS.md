This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Project

Bloodcall — a Bruno-compatible API client in Blood (clean-room rewrite of Bruno's core; `.bru` collections).

- `request.blood` — pure parser for simple `.http` files, env files, variables, substitution, prepare (query/form encoding)
- `bru.blood` — Bruno `.bru` block parser, request converter, collection loader/walker, environment vars
- `client.blood` — HTTP execution via `pkg/http`, response mapping (`execute_prepared`, stub-tested)
- `main.blood` — CLI: `list`, `send`, `run`, `--env`, `--var`, `--verbose`; dispatches `.http` vs `.bru`/dir
- `examples/bruno-demo/` — Bruno-format demo collection (Environments/Public.bru)
- `examples/demo.http` — legacy `.http` demo
- `docs/` — picks, research brief, provenance

## Commands

- `blood test` — unit tests (17)
- `blood check` / `blood lint`
- `blood build -o ./bloodcall` — build the CLI
- `./bloodcall list examples/bruno-demo`
- `./bloodcall send examples/bruno-demo "create thing" --env Public --verbose`
- `./bloodcall run examples/bruno-demo --env Public`

## Rules of thumb

- `blood pkg search <kw>` and `blood map --sig '<ns>.*'` before adding helpers.
- Manifest: `http` + `tls.awslc` (`allow_ffi: true`) with grants in `package.blood`; run `blood pkg lock` after dependency changes.
- HTTP transport needs `http.Client.Reactor` with `allow_http`/`allow_private_ips` for local APIs; `http.Client.Host`/`ClientFetch` are fail-closed and reject localhost.
- Errors in `request`/`bru`/`client` are `pub struct Error { message: str }`; CLI catches and prints them.
- No derived `Clone` in Blood; use `request.clone(req)` and local copy helpers.
- `.bru` closing delimiters must be at column 0; indented `}` lines are content.
- `blood guide`, `pkg/http/README.md`, `pkg/ui/README.md` (for the upcoming GUI).
