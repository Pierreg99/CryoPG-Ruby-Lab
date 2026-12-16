# Ruby Engineering Masterclass — DE

Lernpfad: Lies das Modul, führe die Beispiele aus, ändere eine Eingabe und ergänze einen Test. Externe Dienste sind optional.

## 1. Ruby Core

Quellcode: [core](../../lib/cryopg/core.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 2. Webentwicklung

Quellcode: [web](../../lib/cryopg/web.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 3. API Engineering

Quellcode: [api](../../lib/cryopg/api.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 4. Automatisierung

Quellcode: [automation](../../lib/cryopg/automation.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 5. KI und Bots

Quellcode: [agents](../../lib/cryopg/agents.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 6. Daten

Quellcode: [data](../../lib/cryopg/data.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 7. Gem-Entwicklung

Quellcode: [version](../../lib/cryopg/version.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 8. Sicherheit

Quellcode: [security](../../lib/cryopg/security.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 9. Leistung

Quellcode: [performance](../../lib/cryopg/performance.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 10. Tests

Quellcode: [testing](../../lib/cryopg/testing.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 11. DevOps

Quellcode: [ops](../../lib/cryopg/ops.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## 12. Kreativtechnik

Quellcode: [creative](../../lib/cryopg/creative.rb). Übung: Ergänze einen positiven und einen negativen Test; dokumentiere erwartetes und tatsächliches Ergebnis.

## Praxis

```sh
ruby exe/cryo-ruby health
ruby exe/cryo-ruby stats 1 2 3
ruby apps/discord-bot/main.rb
ruby apps/ai-agents/main.rb
ruby examples/data.rb
ruby examples/creative.rb
ruby benchmarks/core.rb
bundle exec rake test
bundle exec rspec
```

[100 phases](../ROADMAP.md)

## Advanced laboratory / Fortgeschrittenes Labor

Die folgenden Übungen enthalten konkrete Abnahmekriterien.

| Lab | Aufgabe | Abnahme |
|---|---|---|
| [Ruby features](../../examples/advanced.rb) | Refinements, Pattern Matching und Threads ausführen | Ruby Lab → ruby-lab; [1,4,9,16,25] |
| [Scheduling](../../lib/cryopg/jobs.rb) | Fällige Jobs und Wiederholungen testen | No duplicate execution for a completed key |
| [LLM](../../lib/cryopg/llm.rb) | Mock-Transport einsetzen; ungültige Antworten ablehnen | No network request in tests |
| [Active Record](../../examples/active_record.rb) | In-Memory-Datenbank starten | One persisted task |

```sh
ruby examples/advanced.rb
ruby -Ilib test/advanced_test.rb
bundle exec ruby examples/active_record.rb
```


## RUBY-OM Compiler-Engineering-Labor
Lies die [Grammatik und den IR-Vertrag](../OM-ULTRA-WAVE-03.md). Kompiliere das Beispiel mit `ruby runtime/frontend/omc.rb runtime/frontend/example.om.rb` und untersuche Operatorrangfolge, Bytepositionen und Stacktiefe. Prüfe eine undefinierte Variable (Exit 2) und führe `ruby runtime/test/frontend_test.rb` aus. Übung: neue Grammatikregeln nur mit dokumentierter Rangfolge, exaktem IR-Test und Negativtest ergänzen. Ein Frontend ist noch keine vollständige VM.
