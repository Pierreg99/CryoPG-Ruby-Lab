# V3 acceptance / Abnahme
Baseline: PR #4 V2 head c1317db1c6b16cf1aa72e1f6c2aa63afc900f0a9; CI 49442378513 Linux/Windows, docs and integration passed, macOS queued at inspection. V3 extends the same PR.
- 50 registered CLI scripts, 50 GUI schemas, dashboard, declarative plugin SDK, workflow persistence, SQLite migration.
- Platform portable installers and archive smoke jobs, no system package signing or bundled runtimes.
- New CI evidence required at V3 head; no claim of pass until observed.
- No external API or production actions. Data remains local and unencrypted. Backup before migration; revert source changes independently of data schema.
