# ♦ Software Suite V2 / Programmsammlung V2

30 standalone Ruby CLI tools share one command registry. The original eight continue using their existing JSON storage. Six new database tools use parameterized SQLite queries in suite.sqlite3. No migration or external API calls.

30 eigenständige Ruby-Programme nutzen ein gemeinsames Befehlsregister. Die bestehenden acht Programme behalten ihre JSON-Dateien. Sechs neue Programme nutzen SQLite. Keine automatische Migration, kein Netzwerkzugriff für CLI-Werkzeuge.

| Program | DE | Command (after ruby exe/cryo-software) |
|---|---|---|
| [Task Manager](../software/tasks.rb) | Aufgabenmanager | `tasks add TITLE [DATE] / list / done ID / delete ID` |
| [Notes Manager](../software/notes.rb) | Notizen | `notes add TITLE BODY / list / search QUERY / delete ID` |
| [Inventory](../software/inventory.rb) | Lager | `inventory add NAME QUANTITY PRICE / list / adjust ID DELTA / total / delete ID` |
| [Budget Ledger](../software/budget.rb) | Haushaltsbuch | `budget add CATEGORY AMOUNT DATE / list / report MONTH / delete ID` |
| [Integrity](../software/integrity.rb) | Dateiintegrität | `integrity create DIR / verify DIR MANIFEST` |
| [CSV Report](../software/csv.rb) | CSV-Bericht | `csv report FILE COLUMN` |
| [Log Analyzer](../software/logs.rb) | Log-Analyse | `logs report FILE` |
| [Subnet Calculator](../software/subnet.rb) | Subnetzrechner | `subnet inspect CIDR` |
| [JSON Formatter](../software/jsonfmt.rb) | JSON-Formatierer | `jsonfmt format TEXT` |
| [YAML Validator](../software/yamlcheck.rb) | YAML-Validator | `yamlcheck validate TEXT` |
| [Base64 Codec](../software/base64.rb) | Base64-Kodierung | `base64 encode TEXT / decode TEXT` |
| [SHA-256 Checksum](../software/checksum.rb) | SHA-256-Prüfsumme | `checksum file PATH` |
| [UUID Generator](../software/uuid.rb) | UUID-Generator | `uuid generate COUNT` |
| [Text Statistics](../software/textstats.rb) | Textstatistik | `textstats count TEXT` |
| [Line Diff](../software/diff.rb) | Zeilenvergleich | `diff compare OLD NEW` |
| [URL Codec](../software/urlcodec.rb) | URL-Kodierung | `urlcodec encode TEXT / decode TEXT` |
| [Regex Tester](../software/regex.rb) | Regex-Tester | `regex match PATTERN TEXT` |
| [Password Generator](../software/password.rb) | Passwortgenerator | `password generate LENGTH` |
| [Disk Usage](../software/diskusage.rb) | Ordnergrößen | `diskusage report DIR` |
| [Duplicate Finder](../software/duplicates.rb) | Duplikatsuche | `duplicates report DIR` |
| [System Info](../software/sysinfo.rb) | Systeminformationen | `sysinfo report` |
| [Environment Check](../software/envcheck.rb) | Umgebungsprüfung | `envcheck check NAME` |
| [Contacts](../software/contacts.rb) | Kontaktverwaltung | `contacts add NAME EMAIL / list / search QUERY / delete ID` |
| [Bookmarks](../software/bookmarks.rb) | Lesezeichen | `bookmarks add TITLE URL / list / search QUERY / delete ID` |
| [Code Snippets](../software/snippets.rb) | Code-Sammlung | `snippets add TITLE CODE / list / search QUERY / delete ID` |
| [Journal](../software/journal.rb) | Tagebuch | `journal add DATE TEXT / list / search QUERY / delete ID` |
| [Time Tracker](../software/timetracker.rb) | Zeiterfassung | `timetracker add PROJECT MINUTES / list / summary / delete ID` |
| [Reminders](../software/reminders.rb) | Erinnerungsliste | `reminders add TITLE DATE / list / due DATE / done ID / delete ID` |
| [Text Pipeline](../software/pipeline.rb) | Text-Automatisierung | `pipeline run STEPS TEXT` |
| [Unit Calculator](../software/unitcalc.rb) | Einheitenrechner | `unitcalc convert VALUE FROM TO` |

## Run / Start
```sh
ruby exe/cryo-software help
ruby software/jsonfmt.rb format '{"a":1}'
ruby software/pipeline.rb run trim,upper " hello "
bundle install
bundle exec ruby software/contacts.rb --data-dir ./local-data add Ada ada@example.org
bundle exec ruby software/timetracker.rb --data-dir ./local-data add Ruby 60
bundle exec ruby software/timetracker.rb --data-dir ./local-data summary
bundle exec rackup apps/software-studio/config.ru -o 127.0.0.1 -p 9393
```

Open http://localhost:9393/ locally. Web Studio restricts local-file operations, password generation and system inspection. Uses a per-process request token, host and origin checks, escaped output and request size limits. It is not a multi-user authenticated service; do not expose it externally.

Web Studio nur lokal betreiben. SQLite- und JSON-Daten sind unverschlüsselt; private Datenverzeichnisse verwenden. Erinnerungen sind eine Fälligkeitsliste, keine Benachrichtigungsautomation. Der Duplikatfinder löscht keine Dateien; der Diff vergleicht Zeilenpositionen statt eines minimalen Edit-Skripts. Base64-Dekodierung unterstützt UTF-8-Text, keine Binärdateiausgabe. Snippets werden niemals ausgeführt.

## Tests / Prüfungen
```sh
ruby -Ilib test/software_v2_test.rb
bundle exec ruby test/sqlite_suite_contract.rb
bundle exec ruby test/studio_contract.rb
```
[Original software](SOFTWARE.md) · [Registry](../lib/cryopg/software/registry.rb) · [CI](../.github/workflows/ci.yml)

## Desktop GUI / Desktop-Oberfläche

```sh
bundle exec ruby apps/software-desktop/main.rb
```
Requires Tcl/Tk's native wish executable on PATH (or set CRYO_WISH to its executable path). Ubuntu/Debian: install tk. macOS/Windows: install a compatible Tcl/Tk 8.6+ runtime and configure its wish executable. The native Tk frontend invokes the Ruby bridge with a fixed command and sends input only through stdin. All 30 tools are selectable; six SQLite tools require the existing bundle. The window is a shared command workbench, not 30 separately designed GUI applications. Long-running filesystem tasks execute synchronously. No installer is included.

DE: Tcl/Tk installieren, Ruby-Launcher starten. Native Oberfläche mit Dropdown, drei Eingabefeldern und JSON-Ausgabe. Linux-Starttest unter Xvfb; Windows/macOS-GUI benötigen gesonderte Abnahme. Keine Shell-Ausführung aus Nutzereingaben.

[Desktop launcher](../apps/software-desktop/main.rb) · [Bridge test](../test/desktop_bridge_test.rb)
