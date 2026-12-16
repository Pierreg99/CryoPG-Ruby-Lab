![CryoPG Ruby Lab](assets/icons/banner.svg)

# RUBY-OM ULTRA · CryoPG Ruby Lab

Ruby-Engineering-Labor mit 12 Bereichen, ausführbaren Demos und einem 100-Phasen-Plan.

[![Quick Start](assets/icons/start.svg)](docs/QUICKSTART.md) [![Masterclass](assets/icons/masterclass.svg)](docs/en/masterclass.md) [![100 Phases](assets/icons/roadmap.svg)](docs/ROADMAP.md) [![AI Agents](assets/icons/agents.svg)](agents/README.md) [![Security](assets/icons/security.svg)](SECURITY.md) [![Deutsch](assets/icons/german.svg)](README.de.md)

[English](README.md) · [Deutsch](README.de.md)

## Engineering-Bereiche

- [Ruby Core](lib/cryopg/core.rb)
- [Webentwicklung](lib/cryopg/web.rb)
- [API Engineering](lib/cryopg/api.rb)
- [Automatisierung](lib/cryopg/automation.rb)
- [KI und Bots](lib/cryopg/agents.rb)
- [Daten](lib/cryopg/data.rb)
- [Gem-Entwicklung](lib/cryopg/version.rb)
- [Sicherheit](lib/cryopg/security.rb)
- [Leistung](lib/cryopg/performance.rb)
- [Tests](lib/cryopg/testing.rb)
- [DevOps](lib/cryopg/ops.rb)
- [Kreativtechnik](lib/cryopg/creative.rb)

## Starten
```sh
ruby exe/cryo-ruby health
ruby exe/cryo-ruby stats 1 2 3
ruby apps/discord-bot/main.rb
ruby apps/ai-agents/main.rb
```

Die Rails- und Sinatra-Demos benötigen Bundler. Discord ist standardmäßig offline; der KI-Planer ist standardmäßig deterministisch. Keine produktive Freigabe.

[Masterclass DE](docs/de/masterclass.md) · [100 phases](docs/ROADMAP.md) · [Agent profiles](agents/README.md) · [CI](.github/workflows/ci.yml)

Status: Quellcode vorhanden; Tests und externe Integrationen erst nach nachgewiesener Ausführung als erfolgreich markieren.

## Advanced labs
[Language features](examples/advanced.rb) · [Job scheduling](lib/cryopg/jobs.rb) · [Optional LLM adapter](lib/cryopg/llm.rb) · [Active Record](examples/active_record.rb)

## Release & verification / Freigabe und Prüfung
[Frameworks](docs/FRAMEWORKS.md) · [Review checklist](docs/REVIEW.md) · [Release gates](docs/RELEASE.md) · [GraphQL](apps/graphql/config.ru) · [CI](.github/workflows/ci.yml)

## Ruby Software Suite
[![Software Suite](assets/icons/software.svg)](docs/SOFTWARE.md)

Acht eigenständige Programme mit lokaler Datenhaltung, JSON-Ausgabe und Tests.

- [Aufgabenmanager](software/tasks.rb)
- [Notizverwaltung](software/notes.rb)
- [Lagerverwaltung](software/inventory.rb)
- [Haushaltsbuch](software/budget.rb)
- [Dateiintegritätsprüfung](software/integrity.rb)
- [CSV-Berichtsgenerator](software/csv.rb)
- [Log-Analyse](software/logs.rb)
- [Subnetzrechner](software/subnet.rb)

```sh
ruby exe/cryo-software help
ruby exe/cryo-software tasks list
```

## Software Suite V2 — 30 Ruby tools
[Software catalogue / Programmkatalog](docs/SOFTWARE-V2.md) · [Web Studio](apps/software-studio/config.ru)

22 zusätzliche Programme, davon sechs mit SQLite; bestehende JSON-Daten bleiben unverändert.

[Desktop GUI / Desktop-Oberfläche](apps/software-desktop/main.rb) · [V2 tests](test/software_v2_test.rb)

## Software Suite V3 — 50 Ruby programs
[50-tool catalogue / Katalog](docs/SOFTWARE-V3.md) · [Plugin SDK](lib/cryopg/software/plugin_sdk.rb) · [Automation Studio](software/workflow.rb)

[Desktop and Web dashboard](docs/SOFTWARE-V3.md) · [Windows / Linux / macOS installers](docs/INSTALLERS-V3.md)

## RUBY-OM ULTRA — native runtime distribution
[Runtime / Laufzeit](docs/OM-ULTRA.md) · [100 phases](docs/OM-ULTRA-ROADMAP.md) · [Source overlay](runtime/patch.rb)

Pinned CRuby source, native OM identity and SDK, upstream YJIT build and compatibility gates. Source present; native build acceptance requires observed CI.

## Wave 03 — eigenständiges Compiler-Frontend
[![Compiler-Frontend](assets/icons/om-compiler.svg)](docs/OM-ULTRA-WAVE-03.md)

Eigener Lexer, Pratt-Parser, AST mit Quellpositionen und geprüfte Stack-IR für eine begrenzte Ruby-Teilmenge. CRuby-Distribution und 50 Programme bleiben separat erhalten. [Compiler](runtime/frontend/omc.rb) · [Regressionstests](runtime/test/frontend_test.rb).
