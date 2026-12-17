# SECRETS-INDEX — locations only

For every known credential: the service, and **where the real value lives**.
No values, no partial values, no hints — by design. Values themselves live
only in Bitwarden or a Muse Secure Vault registered connection.

Last reviewed: 2026-12-17.

| Service / credential | Env name (if any) | Where the real value lives |
|---|---|---|
| GitHub fine-grained PAT (robertpelloni) | `GITHUB_PAT` | Muse Secure Vault — registered connection `custom.github-pat` |
| Xiaomi MiMo API key (token plan, SGP) | `XIAOMI_MIMO_API_KEY` | Muse Secure Vault — registered connection `custom.xiaomi-mimo` |
| Restream | `RESTREAM_API_KEY` (slot only) | OAuth2 — Muse Secure Vault connection `custom.restream`; no raw key exists |
| Hugging Face token (account RobertPel83) | `HUGGINGFACE_TOKEN` | Bitwarden (stored Dec 16, 2026) |
| GitLab PAT | `GITLAB_PAT` | Bitwarden (stored Dec 16, 2026; token expires 2027-01-15) |
| Stripe — five `STRIPE_*` values (AngelAgent billing) | `STRIPE_*` | Only in `/etc/angelagent.env` on the Hetzner box — nowhere else |
| Bitwarden master password | — | Robert's memory only. Never written to any file. Recovery code on paper (paper copy's confirmation pending) |
| Mercury 2FA backup codes | — | Bitwarden Secure Note (moved Dec 15, 2026); original PDFs kept as a second copy in the sorted documents on pink |
| SSH key — this VM (default pair) | — | `~/.ssh/id_ed25519` on the VM (private key never leaves the machine; `.pub` is shareable) |
| SSH key — pink (GitHub) | — | pink's own registered `id_github` key, on pink only |
| SSH host keys / fleet trust | — | `~/.ssh/known_hosts` per machine; box Ed25519 fingerprint recorded in `~/TOOLS.md` |
| Google / site logins (migration in progress) | — | Bitwarden — accounts are being migrated in gradually, one per sitting; the locations-only master account inventory (4,711 rows) is the migration checklist, kept in `~/workspace/inventory/` |
| Legacy plaintext file on pink (`secret-values-PRIVATE.txt`, Dec 6, 2026) | — | On pink at `C:\Users\hyper\bobbi-system\secrets-purge\` — **existence and location only; contents never opened by Bobbi or any lane.** Disposition (leave / vault into Bitwarden / delete) is Robert's open call |

## Rules that keep this index safe

- Adding a credential to Robert's setup? Add a **row here** (service +
  location) in the same sitting — never the value.
- If a location changes (rotation, new vault item), update the row.
- Anything not in this index and not in Bitwarden should be treated as
  **not vaulted yet** and queued for migration.
