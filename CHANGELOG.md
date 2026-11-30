# Changelog

## 3.0.1 — 2026-11-30 (source hotfix)

- Recover admission after a GUID generation exception during Load.
- Bound migration callback return transfer and close failed or suspended migration coroutines.
- Drop private profile data after terminal release or ownership loss.
- Preserve the v3 storage envelope and public API; no migration is required from 3.0.0.
- Native Luau: 25 existing and 5 new regression suites passed at O0/O1/O2. Live Studio and DataStore not retested.

## 3.0.0 — 2026-11-27

- Generic profile API and explicit v3 storage envelope (breaking change; use a fresh store or explicit offline migration).
- Per-acquisition ownership, atomic writes, release acknowledgement recovery, validated snapshots and bounded background saves.
- 25 regression suites at O0/O1/O2, finite external adversarial audit on rc.3, and maintainer-reported Studio smoke test 9/9 on real DataStore.
- Final module changes only the version string relative to rc.3. No guarantees of crash-proof persistence, cross-server load performance or production certification.
