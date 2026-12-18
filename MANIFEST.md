# MANIFEST — what's in muse-config, and what was kept out

Initial build: 2026-12-17, from the Muse VM's `~/workspace/system/`.

## Included

### Root
- `README.md` — the standard, the sync model, and the no-secret-values rule.
- `.gitignore` — aggressive secret/runtime/OS exclusions.
- `.env.example` — standard env template, names only, values blank.
- `SECRETS-INDEX.md` — locations-only credential index.
- `MANIFEST.md` — this file.

### `config/` (copied from `~/workspace/system/`, each verified clean of credential values)
- `ssh_config_fleet` — fleet SSH stanzas (pink/laptop via Hetzner ProxyJump). Tailnet IPs and key **paths** only; no key material.
- `ssh_config_viabox` — alternate jump route stanzas. Same: addresses and paths only.
- `ssh-fleet-access.md` — fleet SSH route documentation and diagnostics. Describes the proxy mechanism; contains no credential values (its one code snippet reads the proxy URL from the reader's own environment at runtime).
- `language-policy-2026-12-16.md` — Robert's language/stack policy for new code.
- `graduated-autonomy-policy-2026-12-12.md` — the graduated-autonomy rules for agent work.
- `sidechat-memory-protocol.md` — how side chats propose memory facts to main.
- `bible2-api-push.py` — Git Data API push helper (drives the PAT connector; holds no token itself).
- `popup-census.py` — fleet popup census utility.
- `procexp-launch.ps1`, `silence-pass.ps1` — Windows fleet utilities (paths and task names only).
- `cold-archive-silent.vbs`, `soak-silent.vbs` — silent-launch wrappers (paths only).

### `sync/`
- `sync.sh` — bash backup/sync script, dry-run by default.
- `sync.ps1` — PowerShell twin for pink/laptop.

### `env-helper/` (added 2026-12-17, Robert's approval of the injector design)
- `bw-env.ps1` — Windows helper: pulls values from Bitwarden into the calling session's process environment. Prints names/results only.
- `bw-env.sh` — bash twin: `export` lines to stdout for `eval`, plus a values-free `--check` mode.
- `names.map` — env-name → Bitwarden-item-name mapping. Names only.
- `README.md` — the design, per-machine setup, usage, and honest limits.

## Deliberately excluded

| Item | Why |
|---|---|
| `secret-values-PRIVATE.txt` (pink) | A credential **values** file. Never opened, never copied, never committed. Its location is recorded in `SECRETS-INDEX.md`; disposition is Robert's call. |
| Any filled `.env`, anywhere | Values. The repo carries `.env.example` (names only) instead. Robert's original ask — rename the values file to `.env` and fill it with all known keys — was **not** done: it contradicts his own standing rule (values only in Bitwarden) and would put every key into a synced file. |
| `~/workspace/system/system_prompt.md` / `system_prompt.pdf` | Copies of the Muse runtime's own system prompt — Meta-maintained runtime material, not Robert's environment configuration. |
| SSH private keys (`id_ed25519`, `id_github`, …) | Key material never leaves its machine. Configs reference paths only. `.pub` files are not secret and may be added later if useful. |
| `~/TOOLS.md`, `~/AGENTS.md`, `~/MEMORY.md`, home memory tree | Living agent-workspace files that change daily and are maintained by the memory system itself; snapshotting them here would fork the record. |
| Connector credential registrations | Held by the Muse Secure Vault by design; the connector docs in `~/workspace/custom-connectors/` name the services, and `SECRETS-INDEX.md` points at them. |
| Project code, runtime state, logs, databases | Every project keeps its own repo; this repo is configuration only. |
