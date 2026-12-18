# env-helper — Bitwarden env injector

**What it does:** when a shell or a job on one of Robert's machines needs
API keys, these helpers fetch the values from **Bitwarden** at runtime
and place them directly into that session's environment variables — the
job sees a populated environment exactly as if a filled `.env` existed,
but **no file with values ever exists**: not on disk, not in this repo,
not in any sync.

## The rule it exists to honor

Robert's standing rule (see the repo README and `SECRETS-INDEX.md`):
credential **values live only in Bitwarden** (or a Muse Secure Vault
connection) **and in a live process environment** — never in a file.
A synced plaintext `.env` would ride every backup, fold, dedupe, and
repo push the machines run; that is how values leak. So instead of
syncing values, every machine syncs this repo (names only) and pulls
values from the vault, which is the thing that actually syncs.

## Files

| File | What it is |
|---|---|
| `bw-env.ps1` | Windows helper (PowerShell 5.1+): sets the variables in the calling session's process environment. |
| `bw-env.sh` | Bash helper: prints `export NAME=value` lines to stdout for the caller to `eval` (the standard bw-run pattern), plus a values-free `--check` mode. |
| `names.map` | The name mapping: env variable name → Bitwarden item name. **Names only.** Derived from `../.env.example` / `../SECRETS-INDEX.md`. |

Both helpers print only variable **names** and OK/FOUND/MISSING results.
The bash helper sends values to stdout **only** as export lines in eval
mode — never to a file, never to stderr, never to a log. The PowerShell
helper never prints values at all.

## Per-machine setup (one time, Robert's own hands)

1. Clone this repo (or copy `env-helper/` onto the machine).
2. Install the Bitwarden CLI:
   - Windows (pink / laptop): `winget install --id Bitwarden.CLI` — or
     `npm install -g @bitwarden/cli`.
   - Linux (this VM): `npm install -g @bitwarden/cli`, or download the
     CLI zip from vault.bitwarden.com/download and put `bw` on PATH.
3. **Log in — Robert's step, nobody else's:**
   `bw login` (type the master password into Bitwarden's own prompt).
   The helpers never see, store, or log the master password. When the
   vault is locked, each helper invokes `bw unlock --raw`, and again
   the password goes only into Bitwarden's own prompt; the helper
   receives only the session key, held in memory (`BW_SESSION`) for
   that shell session.
4. Make sure the vault items are named as `names.map` expects — the
   convention is an item named exactly like the variable
   (`HUGGINGFACE_TOKEN`, `GITLAB_PAT`, …), stored as a **login item
   whose password field is the key value**. If an item has a different
   name in the vault, edit the right-hand side of its `names.map` line.

## Usage

PowerShell (pink / laptop), from the `env-helper` folder:

```powershell
.\bw-env.ps1                    # every name in names.map
.\bw-env.ps1 HUGGINGFACE_TOKEN  # just one
.\bw-env.ps1 -Check             # report FOUND/MISSING, set nothing
.\bw-env.ps1 -Sync              # bw sync first, then inject
```

Bash (this VM):

```bash
eval "$(./bw-env.sh)"                  # every name in names.map
eval "$(./bw-env.sh HUGGINGFACE_TOKEN)" # just one
./bw-env.sh --check                     # report FOUND/MISSING, no values
./bw-env.sh --sync                      # bw sync first
```

Exit codes (both): 0 all resolved · 1 `bw` CLI missing · 2 not logged
in · 3 some names missing.

## Honest limits

- **Only Bitwarden-stored items resolve.** Per `SECRETS-INDEX.md`,
  `HUGGINGFACE_TOKEN` and `GITLAB_PAT` live in Bitwarden today.
  `GITHUB_PAT` and `XIAOMI_MIMO_API_KEY` live in Muse Secure Vault
  connections, which `bw` cannot read — they will report MISSING until
  Robert also stores them as Bitwarden items. `RESTREAM_API_KEY` has no
  raw key at all (OAuth connection), so it is deliberately unmapped.
- Environment variables are readable by the session's own child
  processes (and, on Linux, via `/proc/<pid>/environ` by the same
  user). That is the nature of env injection — the same exposure a
  filled `.env` would give a process, minus the file that outlives it.
- `BW_SESSION` is itself a live credential for the unlocked vault
  while the shell stays open. Close the shell (or `bw lock`) when done.
- The helpers set **process-scope** variables: they last for that
  shell session and its children, and vanish when it closes. Nothing
  is persisted anywhere — by design. Run the helper again in each new
  session that needs the values.
- Locked-vault prompting depends on the terminal: run the helper from
  an interactive shell (not a detached task) so Bitwarden's own unlock
  prompt can reach you.
