# muse-config

The standard, machine-portable configuration for Robert Pelloni's Muse
environment. One private repo that every machine (this VM, pink, the laptop,
the Hetzner box) can clone to come up **standard**: same fleet SSH routes,
same policies, same env-var names, same sync scripts.

## The one rule

**Secret VALUES never live in this repo.** Not in files, not in git history,
not in commit messages, not in issues. Ever.

- Real credential values live **only in Bitwarden** (the ruled password home)
  or in a Muse Secure Vault registered connection.
- This repo holds *names, structure, templates, and locations*: which
  variables exist (`.env.example`), and where each real value lives
  (`SECRETS-INDEX.md`).
- If a value ever lands here by accident: rotate it first, then scrub.
  A value that touched a file is treated as exposed.

## Layout

| Path | What it is |
|---|---|
| `README.md` | This file — the standard and the rule. |
| `.env.example` | The standard env template: variable **names only**, values blank, each entry pointing at Bitwarden. Copy to `.env` locally and fill from the vault. |
| `SECRETS-INDEX.md` | Locations-only index: for every known credential, where the real value lives. No values, no partial values, no hints. |
| `MANIFEST.md` | What was included in this repo, what was deliberately excluded, and why. |
| `config/` | Non-secret system files: fleet SSH configs, fleet access doc, policy docs, and small fleet utility scripts. |
| `sync/` | Backup/sync scripts that pull a machine's standard files into this layout and push. **Dry-run by default.** |
| `env-helper/` | Bitwarden env injectors (`bw-env.ps1` / `bw-env.sh` + `names.map`): pull values from Bitwarden into a live session's environment at runtime. Values never touch a file. See `env-helper/README.md`. |

## Bringing a new machine up standard

1. Install git and clone this repo (private — authenticate as
   `robertpelloni`).
2. Copy the SSH configs from `config/` into place and read
   `config/ssh-fleet-access.md` for the fleet route (ProxyJump via the
   Hetzner box; never copy key material between machines — each machine
   has its own `~/.ssh/id_ed25519`).
3. Where a project expects a filled `.env`, prefer **not** writing one:
   run `env-helper/bw-env.ps1` (Windows) or `eval "$(env-helper/bw-env.sh)"`
   (bash) to inject the values from Bitwarden into the session's
   environment at runtime. If a file is genuinely unavoidable, copy
   `.env.example` to `.env` and fill each value **from Bitwarden by
   hand** — and never commit the result.
4. Run `sync/sync.sh --dry-run` (or `sync\sync.ps1 -DryRun`) to see how
   the machine's current standard files differ from the repo; run it
   without the flag to reconcile.

## Sync model

- `config/` is the canonical copy of the standard files. Machines pull
  from it; improvements are pushed back through the sync script so every
  machine converges on the same standard.
- The repo itself is backed up by being on GitHub (private). Cloning it
  anywhere restores the full standard — minus the secrets, which are
  restored from Bitwarden, by design.

## What this repo is NOT

- Not a credential store. See Bitwarden.
- Not a backup of project code — every project keeps its own repo.
- Not a place for runtime state, logs, or databases.
