# yammr documentation

What is here, and who each piece is for.

| You want to | Read |
|---|---|
| Stand up a yammr service on AWS, with Globus sign-in and vLLM on a GPU machine | [setup-guide.md](setup-guide.md) (or the self-contained [setup-guide.html](setup-guide.html)) |
| Change the code | [developer-guide.md](developer-guide.md) — architecture, module ownership, security invariants, workflow gates |
| See the flows drawn | [diagrams/](diagrams/) — sign-in sequence, request path, overall architecture |
| Copy working configuration and service files | [examples/](examples/) — nginx, systemd, vLLM, and a commented Globus `config.toml` |
| Get oriented in the repo as a whole | [../README.md](../README.md) and [../AGENTS.md](../AGENTS.md) |

The single reference for user-facing behavior is the setup guide. The single reference for the
security model is the developer guide's *Security invariants* section. When behavior changes,
both move together, and `setup-guide.html` is rebuilt with `build.sh` (needs pandoc 3+).

## Writing style

These documents are read by people and by agents. Contributions should hold to:

- **One term each.** *Claim*, *session*, *token*, *allowlist* (in configuration and code),
  *allowed accounts* (in prose). Never "whitelist"; never alternate between "authorized" and
  "allowed" for the same thing within a document.
- **Reference material as tables.** Settings, error codes, checklists.
- **Guarantees stated positively, one per line** (see the invariants list in the developer guide).
- **Defaults stated once**, where the setting is defined, and linked from everywhere else. The
  deny-all default of the allowlist is documented in the setup guide's settings table.
- **Steps are numbered and show expected output.** Commands appear exactly as they must be run.

The setup guide also carries **Status** labels and *known limitations* tables; keep them honest —
"tested on AWS" means someone ran it there, "inferred from the source" means no one has.
