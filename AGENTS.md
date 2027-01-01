This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Project

Bolus — file-first, agent-native API client in Blood (Yaak/Bruno-inspired).

- `request.blood` — pure parser: `.http` files, env files, variables, substitution, prepare
- `client.blood` — HTTP execution via `pkg/http`, response mapping (stub-tested)
- `main.blood` — CLI: `list`, `send`, `--env`, `--var`, `--verbose`
- `examples/` — demo collection + env
- `docs/` — picks, research brief, provenance

## Commands

- `blood test` — unit tests (parser, env, substitution, stub HTTP)
- `blood check` / `blood lint`
- `blood build -o ./bolus` — build the CLI
- `./bolus list examples/demo.http`
- `./bolus send examples/demo.http repo`

## Rules of thumb

- `blood pkg search <kw>` and `blood map --sig '<ns>.*'` before adding helpers.
- `dep` manifest: `http` + `tls.awslc` (`allow_ffi: true`) with grants in `package.blood`; don't commit `package.lock` changes without running `blood pkg lock`.
- HTTP transport needs `http.Client.Reactor` with `allow_http`/`allow_private_ips` for local APIs; `http.Client.Host`/`ClientFetch` are fail-closed and reject localhost.
- Errors in `request`/`client` are `pub struct Error { message: str }`; CLI catches and prints them.
- No derived `Clone` in Blood; use `request.clone(req)`.
- Docs: `blood guide`, `pkg/http/README.md`, `pkg/ui/README.md` (for the upcoming GUI).
