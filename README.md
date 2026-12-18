# Yet Another Multiplexing Model Relay

YAMMR puts single sign-on (Globus, Okta, any OIDC provider) and per-user API tokens in front of
an OpenAI-compatible model server (SGLang, vLLM, Ollama, ...), so a team can share a large model
without sharing one key.

**Access is closed by default.** Only accounts whose email is on the `allowlist` in the
configuration file get in — for the dashboard and for `/v1` API calls alike. An unset list denies
everyone, and the start-up log says so.

This is prototype-level code! It may eat your homework, cats, etc.

## Documentation

- **Set up and run a deployment** (Globus sign-in, nginx on AWS, vLLM on AMD GPUs):
  [docs/setup-guide.md](docs/setup-guide.md), or open `docs/setup-guide.html` in a browser.
- **Change the code** (architecture, security invariants, workflow): read
  [docs/developer-guide.md](docs/developer-guide.md) first (or its self-contained
  `docs/developer-guide.html`). Agents start at [AGENTS.md](AGENTS.md).
- **Everything under `docs/`**: [docs/README.md](docs/README.md).

## Build and run

[rebar3](https://rebar3.org) with Erlang/OTP 27 or later:

    rebar3 compile          # build
    rebar3 eunit            # tests
    rebar3 shell            # dev node; set YAMMR_CONFIG_PATH to a local TOML first
    rebar3 as prod release  # self-contained release in _build/prod/rel/yammr
