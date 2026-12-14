# Release gates / Freigabekriterien
- License: no new license granted; repository owner must choose one before external distribution. Public visibility is not an open-source license.
- Gem publication: only package and verify local artifacts. RubyGems publication requires owner approval and credentials; no automatic push.
- Signing: [ephemeral test signing](../scripts/sign_package.rb) is an integrity exercise, not trusted release identity.
- Staging: [local loopback smoke test](../scripts/staging.sh), not a remote environment.
- Rollback: [local atomic rollback drill](../scripts/rollback_drill.rb), not a production rollback.
- Release approval: require exact HEAD, successful checks, no known critical advisories, owner license choice and review. Do not equate a green CI run with publication approval.
- Live Discord/LLM: explicit authorization, tokens kept outside repository; no live calls in CI.
DE: Keine externe Veröffentlichung, keine neue Lizenzvergabe und keine Produktivfreigabe ohne Eigentümerentscheidung. Lokale Signatur und Staging sind Übungen.

## Dependency lock evidence
Gemfile.lock was resolved by GitHub Actions run 49394444304, job 152027110015, from commit cb7bda127a76f0f9be352d0544e0cabe2ba3bf7d. The audit reported no vulnerabilities. The next run uses frozen mode. This is not a permanent guarantee against future advisories.
