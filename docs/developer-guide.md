# yammr developer guide

How yammr works on the inside, and the rules a change must follow. Read this before touching
`src/`. For setting up and operating a deployment, see the [setup guide](setup-guide.md); for an
overview of everything under `docs/`, see [docs/README.md](README.md).

## What yammr is, in four sentences

People sign in through an OIDC identity provider (Globus, Okta, ...), land on a small dashboard,
and generate an API token there. Programs then call yammr's OpenAI-compatible `/v1` endpoints with
that token, and yammr relays each request to the model server behind it, swapping the user's token
for the model server's own key. Authentication ("who is this?") is the identity provider's job;
authorization ("may this account use the service?") is yammr's, and is decided by one allowlist of
email addresses in the configuration file. An unset or empty allowlist denies everyone: sign-in is
closed by default, and the boot log says so.

## The two request paths, step by step

**Browser sign-in.** `/yammr/auth/login` sends the browser to the identity provider with a
one-time state held in `yammr_auth_store`. The provider returns the browser to
`/yammr/auth/callback`, which exchanges the code for an ID token, verifies it, and reads its
claims. The `email` claim is checked against the allowlist. Allowed: a session is started and the
browser goes to `/dashboard`. Not allowed: no session is created, the browser goes back to the
sign-in page with a "not authorized" notice, and the log records the email.

**API request.** `yammr_oai_proxy` accepts four paths (`GET /v1/models`, `POST
/v1/chat/completions`, `POST /v1/completions`, `POST /v1/embeddings`) and rejects any other with
`403`. It then verifies the bearer token against `yammr_tokens`, which resolves it to the email it
was issued for. That email is checked against the allowlist, and only then is the request relayed
upstream. A valid token whose owner is no longer allowed gets a `403` with
`"Account not authorized"`.

## Where each thing lives

Each kind of knowledge has exactly one home. If you need one of these facts, change it only in its
module.

| Module | The one home of |
|---|---|
| `yammr_app` | Wiring: routes, listeners, the boot log |
| `yammr_sup`, `yammr_oauth_sup` | Supervision trees |
| `yammr_config` | The configuration file: read once at boot, validation |
| `yammr_allowlist` | The allowlist rule: who is authorized. The only reader of `[oidc] allowlist` |
| `yammr_auth_handler` | The OIDC endpoints: login, callback, logout |
| `yammr_auth_store` | Short-lived state: sign-in handshakes and sessions (in-memory, with TTLs) |
| `yammr_session` | Browser sessions: cookie shape, what a "user" is |
| `yammr_tokens` | API tokens: generation, verification, revocation; DETS on disk, ETS cache |
| `yammr_oai_proxy` | The `/v1` relay: allowed paths, upstream connection, streaming |
| `yammr_ui` | The web pages and fragments (erlydtl templates under `priv/ui/templates/`) |
| `yammr_oidcc` | Accessors for the `oidcc` library's record-based API |
| `yammr_util` | Shared helpers: random tokens, JSON error replies, `public_url` |

Templates live in `priv/ui/templates/` and compile to modules at build time; static assets in
`priv/ui/static/`.

## Security invariants

Every change must keep these promises. If one of them no longer fits, change it here in the same
commit and say why.

1. The allowlist is checked **before** a session is created, never after.
2. Every `/v1` request re-verifies the token owner against the allowlist, so removing an account
   takes effect for tokens already issued (on the next request after restart).
3. `yammr_allowlist` is the only module that reads `[oidc] allowlist`. Nothing else touches the
   key, and no module keeps its own copy of the list.
4. An unset or empty allowlist means deny-all. There is no configuration in which yammr silently
   accepts every account.
5. The allowlist matches email addresses exactly, compared case-insensitively. An account with no
   `email` claim matches nothing and is denied.
6. Denials are logged with the account's email, never with a token or secret.
7. The `/v1` path restriction (the four relayed paths) is independent of the account allowlist;
   both must pass.

The identity provider is not part of authorization. What it does (for example Globus's "Required
Identity") is a second, upstream control; the setup guide recommends using both.

## Workflow and gates

    rebar3 compile
    rebar3 eunit
    rebar3 fmt --check
    rebar3 hank
    rebar3 xref

All five pass before a commit. `rebar3 shell` starts a dev node with `config/sys.config`; point
`YAMMR_CONFIG_PATH` at a local TOML file to try sign-in paths by hand.

Tests live in `test/`. Unit tests there must not need a network, an identity provider, or a
running yammr: inject configuration the way `test/yammr_allowlist_tests.erl` does.

## Keep the documents true

A change to behavior updates, in the same change:

- this file, when a module's role, an invariant, or a gate changes;
- `docs/setup-guide.md`, when anything an operator sees changes — settings, log lines, error
  codes, sign-in screens;
- the HTML copies: after editing either guide's markdown, run `docs/build.sh` to rebuild both
  `docs/setup-guide.html` and `docs/developer-guide.html`;
- `docs/diagrams/`, when a flow it draws changes;
- `config.toml.example` and `docs/examples/config.globus.toml.example`, when a setting is added,
  renamed, or changes meaning;
- module header comments, when a module gains or loses a responsibility;
- `AGENTS.md`, when any of the above move.

## Extending yammr

- **A new setting**: add the key to `config.toml.example` with a comment, read it in exactly one
  module, validate it in `yammr_config:validate/1` if a wrong value would otherwise fail
  confusingly, and list it in the setup guide's "Every setting explained" table.
- **A new `/v1` path**: extend `yammr_oai_proxy:allowed/2` and the matching tables in the setup
  guide. Token verification and the allowlist check apply to every path automatically.
- **A new web page or fragment**: add the route in `yammr_ui:routes/0`, a template under
  `priv/ui/templates/`, and a `handle/4` clause. Pages behind sign-in get the session and
  allowlist checks for free in `yammr_ui:init/2`.
- **A new authorization rule** (groups, domains, an admin UI): it lives in `yammr_allowlist`, and
  the invariants above are the spec it must satisfy or amend.

## Notes for agents working in this repo

- `README.md` says prototype-level, and means it: there is little defensive code around
  configuration errors. Prefer failing loudly at boot over silently degrading.
- Configuration is read once at boot into the `yammr_config` server; there is no reload. Design
  runtime behavior accordingly (the allowlist works this way deliberately: removal takes effect at
  the next restart).
- Sessions are in-memory; a restart signs everyone out of the website but not the API.
- `priv/yammr-sample.toml` is stale on purpose and kept as history; do not copy from it.
  `config.toml.example` tracks the code.
