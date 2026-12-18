# AGENTS.md

Entry point for any agent or human working in this repository. Read it first, then follow the
links.

## What this is

**yammr** — Yet Another Multiplexing Model Relay. An Erlang/OTP service (cowboy + `oidcc`) that
puts single sign-on and per-user API tokens in front of an OpenAI-compatible model server
(SGLang, vLLM, Ollama, ...). It is prototype-level code.

## Where things live

| Path | Contains |
|---|---|
| `src/` | The application, one module per responsibility |
| `test/` | Unit tests (no network, no identity provider) |
| `priv/ui/` | erlydtl templates and static assets for the web UI |
| `priv/yammr-sample.toml` | Stale sample config kept as history — do **not** copy it |
| `config.toml.example` | The configuration reference; tracks the code |
| `config/` | Release config (`sys.config`, `vm.args`) |
| `docs/` | All documentation |

## Documentation map

- **Orientation for all of `docs/`**: [docs/README.md](docs/README.md)
- **Users and operators**: [docs/setup-guide.md](docs/setup-guide.md) — deploy on AWS with Globus
  sign-in, including settings, operations, and troubleshooting
- **Developers**: [docs/developer-guide.md](docs/developer-guide.md) — architecture, module
  ownership, security invariants, workflow gates. Read it before changing `src/`

A change to behavior updates the documents that describe it, in the same change; the developer
guide lists exactly which.

## The one rule that cannot wait

Access is **closed by default**: only accounts whose email is on the `[oidc] allowlist` can sign
in or use `/v1`. An unset or empty allowlist denies everyone, and the boot log says so. Do not
weaken this, and do not read `allowlist` anywhere but `yammr_allowlist`.

## Gates

Everything below must pass before a commit:

    rebar3 compile
    rebar3 eunit
    rebar3 fmt --check
    rebar3 hank
    rebar3 xref

After editing a markdown guide under `docs/`, rebuild the HTML copies with `docs/build.sh`
(needs pandoc 3+; it regenerates both `setup-guide.html` and `developer-guide.html`).
