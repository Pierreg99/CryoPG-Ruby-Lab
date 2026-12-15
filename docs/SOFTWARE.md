# CryoPG Ruby Software Suite / Ruby-Programmsammlung

Eight standalone command-line utilities, no remote service required. Ruby 3.3+; install csv if it is absent. Use the unified executable or the scripts in [software](../software). Each command returns JSON. Errors exit 2, integrity mismatch exits 3. Help exits 0.

Acht eigenständige CLI-Programme mit lokaler Datenhaltung. Keine API-Kosten, keine externen Dienste. Für persönliche Daten einen privaten Datenordner verwenden; keine Verschlüsselung der JSON-Dateien. Die Programme löschen keine Nutzerdokumente; delete entfernt nur den explizit gewählten Datenbankeintrag.

| Tool | Purpose / Funktion | Example (after ruby exe/cryo-software) |
|---|---|---|
| [tasks](../software/tasks.rb) | Task Manager / Aufgabenmanager | `tasks add 'Build app' 2026-12-30` |
| [notes](../software/notes.rb) | Notes Manager / Notizverwaltung | `notes add Ruby 'Local note'` |
| [inventory](../software/inventory.rb) | Inventory Manager / Lagerverwaltung | `inventory add Cable 4 2.50` |
| [budget](../software/budget.rb) | Budget Ledger / Haushaltsbuch | `budget add Food -2.35 2026-12-15` |
| [integrity](../software/integrity.rb) | File Integrity Monitor / Dateiintegritätsprüfung | `integrity create ./data` |
| [csv](../software/csv.rb) | CSV Report Generator / CSV-Berichtsgenerator | `csv report sales.csv amount` |
| [logs](../software/logs.rb) | Log Analyzer / Log-Analyse | `logs report app.log` |
| [subnet](../software/subnet.rb) | Subnet Calculator / Subnetzrechner | `subnet inspect 192.0.2.45/24` |

## Quick start / Schnellstart

```sh
ruby exe/cryo-software --data-dir ./local-data tasks add "Ship Ruby Lab"
ruby exe/cryo-software --data-dir ./local-data tasks list
ruby software/notes.rb --data-dir ./local-data add "Ruby" "Hello world"
ruby software/inventory.rb --data-dir ./local-data add Cable 4 2.50
ruby software/budget.rb --data-dir ./local-data add Food -2.35 2026-12-15
ruby software/budget.rb --data-dir ./local-data report 2026-12
ruby software/subnet.rb inspect 2001:db8::/64
```

Use the returned ID for done, adjust or delete. Money input uses a decimal point, output is integer cents (no currency conversion). Positive budget values are income; negative values are expenses. Inventory is nonnegative. Subnet address counts include all addresses.

## Integrity / Integrität

```sh
ruby software/integrity.rb create ./data > manifest.json
ruby software/integrity.rb verify ./data manifest.json
```

Save the manifest outside the scanned directory. Symlinks within the tree are skipped. The manifest is a checksum inventory, not a backup or signed attestation. Do not scan files being modified concurrently. The log analyzer counts standard uppercase levels; it does not parse every logging format. CSV reports require valid decimal amounts, no thousands separators.

## Storage / Datenspeicherung

Default: ~/.cryo-ruby; override via --data-dir or CRYO_DATA_DIR. File locking and atomic replacement protect cooperating local processes. Use a private local filesystem; network filesystems and crash durability are not certified. Back up JSON data independently.

## Tests / Prüfungen

```sh
ruby -Ilib test/software_test.rb
ruby benchmarks/baseline.rb
```

[Source](../lib/cryopg/software/cli.rb) · [Tests](../test/software_test.rb) · [CI](../.github/workflows/ci.yml)
