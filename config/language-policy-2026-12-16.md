# Workspace Language Policy — Robert's ruling, Dec 16, 2026

Origin: ruled for bob's game (Dec 16, blanket approval + refinement ~11:22–11:27 EST), then generalized by Robert's order ~11:28 EST: "apply language rules (in general) to whole workspace (but tell me where it would cause problems)."

## The rules (general form)

1. **Go is the house default** for new native, service, and tool work.
2. **Rust is reserved for only the most hardcore low-level layers and primitives** — and only where measurement (benchmark/profiler evidence) shows a *perceptible* benefit. If the benefit is adequate-but-imperceptible, use Go. Rust carries a burden of proof, everywhere, always.
3. **Everything else is built on top in Go.**
4. **TypeScript is browser-only** (the canonical bobsgameweb build stands per Q1).
5. **Java is honored reference / port source**, not a language for new work.
6. **Python only where forced** by an ecosystem (ML tooling, platform SDKs with no viable alternative) — carried over from the HyperNexus language policy; a general policy without this clause would criminalize working tooling.
7. **PowerShell is Windows substrate glue** (fleet loops, scheduled tasks, machine scripts), not application code — classified so the fleet is not non-compliant by construction.

## Scope

- The rules govern **new code and new components** across the workspace.
- They are **not a rewrite mandate**. Existing projects keep their stacks; a migration of any existing stack is a separate ruling per project.
- Where a prior locked ruling conflicts (per-project stack locks), the conflict is listed in the problem inventory below and the prior ruling holds until Robert rules otherwise.

## Problem inventory (reported to Robert, Dec 16)

**Direct conflicts with locked rulings:**
- HyperNexus/AngelAgent tenant API — Node/TypeScript server-side under the Nov 25 locked stack (Go kernel + Node tenant API); rule 4 (TS browser-only) already bends there by design.
- bobsgameweb Node backend skeleton — server-side TS in the canonical build's own house.

**Languages the rules don't cover (blanket application is undefined, not just costly):**
- PHP — both WordPress sites (unitedbeats.org, robertpelloni.com). PHP is production reality there; the policy has no PHP clause and none is invented.
- C# — the Unity install on the laptop serves a C# workflow wherever it's used.
- CORRECTION (Robert, Dec 16 ~11:31 EST): FWBer is **all TypeScript now** — the Laravel/PHP backend in the older record is gone. FWBer therefore raises no PHP conflict; its position under the policy is the ordinary one for a coherent full-stack TS product (see grandfathering below).

**Live products where a rewrite under the rules would be vandalism:**
- FWBer (all-TS, live v2.3.145), RealEstateCRM (TS/Prisma, live deploy), sales_bot (Python, suite 266/266 green). Grandfathered; the rules apply to their *new* sibling components, not their cores.

**Python-forced zones (covered by rule 6):**
- Diarization (pyannote), embedding/ML tooling, music/IA pipeline tooling, fleet check scripts (fleet-db-check.py).

**Special case:**
- bobfilez / BobCore — fo_core is a C-ABI core by design (language-neutral primitives); rule 3 fits its *shells* (Go on top), not the core itself. BobCore's own architecture remains unruled; this policy does not settle it.
