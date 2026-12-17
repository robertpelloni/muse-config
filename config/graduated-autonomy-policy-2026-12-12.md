# Graduated Autonomy Policy — Dec 12, 2026

Robert's directive (main chat, Dec 12, 2026): pushes to main, deploys, and sends become AUTOMATIC as part of the process — done very intelligently, with multiple models debating and verifying the most delicate decisions, and a human involved only when absolutely necessary. Billing joins EVENTUALLY (Robert's word), in a later phase with caps — not yet.

This supersedes the blanket "Robert approves each" holds for fleet/lane work. Robert's word still overrides everything, instantly, at any time.

## Tiers

- **T0 — Local / reversible.** Branch work, local edits, internal docs, tests, reports. No gate beyond the working agent. (Already autonomous.)
- **T1 — Pushes to main + deploys.** Requires ALL automated gates green AND a council pass (below). Gates: relevant test suite passes; build passes; diff scope matches the assigned task (no stray changes); post-deploy health check + read-back verification planned; rollback path identified before the action.
- **T2 — External sends.** T1-style gates adapted to content: every claim/price in the message verified against the approved record; recipient appropriate to the content; no new commitments created. Council pass required. Phase 1 covers already-approved content classes only (e.g., previously approved posts, status reports, lane correspondence). Personal/relationship messages, and anything committing money, dates, or legal positions, are NOT T2 — they escalate.
- **T3 — Human always (until a later phase changes it).** Billing and money movement; credential changes; destructive or irreversible actions; actions affecting third parties' rights or data; anything the council cannot reach consensus on; anything that fails its gates twice.

## The council gate

- **Composition:** minimum two independent models from different providers; three when the proposer flags the action delicate. Providers available in the fleet: Claude, Codex, Gemini, MiMo, Z.ai, Kimi.
- **Process:** the proposer states the action and its evidence. Reviewers independently verify — the actual diff, the test results, the destination, the claims — and may object. Every objection must be resolved with evidence or the action escalates to Robert. T1/T2 require a unanimous pass.
- **Records:** every gated action is logged (action, evidence, votes, objections, outcome) in the autonomy log. Robert gets immediate notice of T2 actions and a daily digest of T1 actions.

## Escalation — "absolutely necessary" means

No council consensus · gates fail twice · the action is irreversible · third-party rights or data are affected · the situation is novel and outside this policy · the council flags low confidence. Escalations go to Robert in main chat with the full record attached.

## Safety rails

- **Kill switch:** Robert's word stops all gated autonomy immediately and reverts every tier to approve-each.
- **Auto-pause:** two failed gated actions in one day pause that tier pending Robert's review.
- **Platform safeguards unchanged:** runtime approval cards still apply where they exist. This policy governs the lanes' behavior; it does not waive platform-level safeguards.
- **Audit:** the log is append-only. Weekly summary to Robert.

## Phasing

- **Phase 1 (now):** T1 for fleet project work; T2 for already-approved content classes.
- **Phase 2:** broader T2 sends, on the Phase 1 record.
- **Phase 3 (eventually, Robert's explicit word + hard caps):** billing.

## Amendment — Dec 15, 2026 (Robert, main chat)
Commit + push no longer requires a council pass or a per-batch waiver. Standing rule in Robert's words: "always commit push if no issues." Conditions carried from his Dec 15 instructions: automated checks run first (test suites, conflict checks); if anything does not pass, STOP and report to Robert immediately — he explicitly wants to hear about any push that does not pass. This amendment covers commit/push only; deploys and sends keep their existing gates, and billing, credentials, irreversible actions, and third-party rights remain human-always (T3).
