# ♦ Software Suite V3 / Programmsammlung V3
50 programs: [30 previous tools](SOFTWARE-V2.md) and 20 new tools below. Existing JSON storage is unchanged; SQLite migrates schema 0/1 to 2 in a transaction. Backup the database before first V3 use; close other sessions. Older versions do not understand new records; restore backup only after saving subsequent data.

| Tool | DE | Command |
|---|---|---|
| [Hex Codec](../software/hex.rb) | Hex-Kodierung | `hex encode TEXT / decode HEX` |
| [Slug Generator](../software/slug.rb) | Slug-Generator | `slug make TEXT` |
| [Word Frequency](../software/wordfreq.rb) | Worthäufigkeit | `wordfreq count TEXT` |
| [Line Filter](../software/linefilter.rb) | Zeilenfilter | `linefilter match NEEDLE TEXT` |
| [Markdown Contents](../software/mdtoc.rb) | Markdown-Inhaltsverzeichnis | `mdtoc extract TEXT` |
| [HTML Codec](../software/htmlcodec.rb) | HTML-Kodierung | `htmlcodec escape TEXT / unescape TEXT` |
| [Timestamp Converter](../software/timestamp.rb) | Zeitstempel | `timestamp fromunix SECONDS / tounix ISO8601` |
| [Date Calculator](../software/datecalc.rb) | Datumsrechner | `datecalc days START END / add DATE DAYS` |
| [Color Converter](../software/color.rb) | Farbkonverter | `color rgb HEX / hex R G B` |
| [Statistics](../software/statistics.rb) | Statistik | `statistics summary NUMBERS` |
| [Version Comparator](../software/semver.rb) | Versionsvergleich | `semver compare VERSION_A VERSION_B` |
| [JSON Pointer](../software/jsonquery.rb) | JSON-Pointer | `jsonquery get JSON POINTER` |
| [JSON Merge](../software/jsonmerge.rb) | JSON-Zusammenführung | `jsonmerge merge LEFT RIGHT` |
| [CSV Text Converter](../software/csvtext.rb) | CSV-Textkonverter | `csvtext convert TEXT` |
| [Project Tracker](../software/projects.rb) | Projektverwaltung | `projects add NAME STATUS / list / search QUERY / delete ID` |
| [Reading List](../software/readinglist.rb) | Leseliste | `readinglist add TITLE AUTHOR / list / search QUERY / delete ID` |
| [Habit Tracker](../software/habits.rb) | Gewohnheiten | `habits add NAME DATE / list / search QUERY / delete ID` |
| [Ticket Tracker](../software/tickets.rb) | Ticketverwaltung | `tickets add TITLE PRIORITY / list / search QUERY / delete ID` |
| [Automation Studio](../software/workflow.rb) | Automatisierungsstudio | `workflow save NAME STEPS / list / run ID TEXT / delete ID` |
| [Plugin Workbench](../software/plugin.rb) | Plugin-Werkstatt | `plugin validate MANIFEST / run MANIFEST TEXT` |

```sh
ruby software/hex.rb encode Ruby
ruby software/statistics.rb summary 1,2,3
bundle exec ruby software/projects.rb add Lab active
bundle exec ruby software/workflow.rb save Normalize trim,upper
bundle exec ruby software/workflow.rb list
```
Use the workflow ID from list to run: `ruby software/workflow.rb run ID " hello "`. Runs are manual, bounded text transformations, with successful execution metadata recorded in SQLite (not input/output). No background scheduler, shell execution or network plugins.

## Plugin SDK / Erweiterungen
[SDK source](../lib/cryopg/software/plugin_sdk.rb) · [Manifest example](../plugins/example.json).
Manifest keys: sdk (1), id, steps. Allowed transforms: trim, upper, lower, reverse, sort-lines, unique-lines. Validate or run with the plugin CLI; pass manifest as JSON text, not a path. No arbitrary Ruby loading, eval, subprocesses or external packages. SDK is declarative, not a general-purpose plugin sandbox.

DE: Lokale Daten bleiben unverschlüsselt. Migration mit Transaktion, unbekannte neuere Schemata werden abgelehnt. Automationen werden manuell gestartet; Plugins führen ausschließlich erlaubte Textoperationen aus. Markdown-Inhaltsverzeichnis unterstützt ATX-Überschriften und einfache Backtick-Codeblöcke; Versionsvergleich nur numerische Release-Triplets; JSON Merge ist flach.

## Acceptance / Abnahme
```sh
ruby -Ilib test/software_v3_test.rb
bundle exec ruby test/sqlite_v3_contract.rb
```

## Individual GUI modules / Einzelansichten
[GUI registry](../lib/cryopg/software/gui.rb) provides 50 tool-specific action/field schemas. Desktop launcher supports --tool ID; dashboard renders separate tool routes, labeled fields and multiline inputs for browser-allowed tools. Local filesystem and secret/system utilities remain desktop/CLI only. The GUI uses reusable widgets, not 50 unrelated graphical engines. [Installers](INSTALLERS-V3.md)
