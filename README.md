![CryoPG Ruby Lab](assets/icons/banner.svg)

# RUBY-OM ULTRA · CryoPG Ruby Lab

Ruby engineering laboratory with 12 domains, runnable demos and a 100-phase delivery plan.

[![Quick Start](assets/icons/start.svg)](docs/QUICKSTART.md) [![Masterclass](assets/icons/masterclass.svg)](docs/en/masterclass.md) [![100 Phases](assets/icons/roadmap.svg)](docs/ROADMAP.md) [![AI Agents](assets/icons/agents.svg)](agents/README.md) [![Security](assets/icons/security.svg)](SECURITY.md) [![Deutsch](assets/icons/german.svg)](README.de.md)

[English](README.md) · [Deutsch](README.de.md)

## Engineering domains

- [Core](lib/cryopg/core.rb)
- [Web](lib/cryopg/web.rb)
- [API](lib/cryopg/api.rb)
- [Automation](lib/cryopg/automation.rb)
- [Agents & Bots](lib/cryopg/agents.rb)
- [Data](lib/cryopg/data.rb)
- [Gem SDK](lib/cryopg/version.rb)
- [Security](lib/cryopg/security.rb)
- [Performance](lib/cryopg/performance.rb)
- [Testing](lib/cryopg/testing.rb)
- [DevOps](lib/cryopg/ops.rb)
- [Creative](lib/cryopg/creative.rb)

## Run
```sh
ruby exe/cryo-ruby health
ruby exe/cryo-ruby stats 1 2 3
ruby apps/discord-bot/main.rb
ruby apps/ai-agents/main.rb
```

Rails and Sinatra demos require Bundler. Discord defaults to offline; the agent planner defaults to deterministic offline mode. Not approved for production.

[Masterclass EN](docs/en/masterclass.md) · [100 phases](docs/ROADMAP.md) · [Agent profiles](agents/README.md) · [CI](.github/workflows/ci.yml)

Status: source present; mark tests and external integrations successful only after observed execution.

## Advanced labs
[Language features](examples/advanced.rb) · [Job scheduling](lib/cryopg/jobs.rb) · [Optional LLM adapter](lib/cryopg/llm.rb) · [Active Record](examples/active_record.rb)

## Release & verification / Freigabe und Prüfung
[Frameworks](docs/FRAMEWORKS.md) · [Review checklist](docs/REVIEW.md) · [Release gates](docs/RELEASE.md) · [GraphQL](apps/graphql/config.ru) · [CI](.github/workflows/ci.yml)

## Ruby Software Suite
[![Software Suite](assets/icons/software.svg)](docs/SOFTWARE.md)

Eight standalone tools with persistent local storage, JSON output and tests.

- [Task Manager](software/tasks.rb)
- [Notes Manager](software/notes.rb)
- [Inventory Manager](software/inventory.rb)
- [Budget Ledger](software/budget.rb)
- [File Integrity Monitor](software/integrity.rb)
- [CSV Report Generator](software/csv.rb)
- [Log Analyzer](software/logs.rb)
- [Subnet Calculator](software/subnet.rb)

```sh
ruby exe/cryo-software help
ruby exe/cryo-software tasks list
```

## Software Suite V2 — 30 Ruby tools
[Software catalogue / Programmkatalog](docs/SOFTWARE-V2.md) · [Web Studio](apps/software-studio/config.ru)

22 additional tools, six backed by SQLite; existing JSON data remains unchanged.

[Desktop GUI / Desktop-Oberfläche](apps/software-desktop/main.rb) · [V2 tests](test/software_v2_test.rb)

## Software Suite V3 — 50 Ruby programs
[50-tool catalogue / Katalog](docs/SOFTWARE-V3.md) · [Plugin SDK](lib/cryopg/software/plugin_sdk.rb) · [Automation Studio](software/workflow.rb)

[Desktop and Web dashboard](docs/SOFTWARE-V3.md) · [Windows / Linux / macOS installers](docs/INSTALLERS-V3.md)

## RUBY-OM ULTRA — native runtime distribution
[Runtime / Laufzeit](docs/OM-ULTRA.md) · [100 phases](docs/OM-ULTRA-ROADMAP.md) · [Source overlay](runtime/patch.rb)

Pinned CRuby source, native OM identity and SDK, upstream YJIT build and compatibility gates. Source present; native build acceptance requires observed CI.

## Wave 03 — independent compiler frontend
[![Compiler frontend](assets/icons/om-compiler.svg)](docs/OM-ULTRA-WAVE-03.md)

Independent lexer, Pratt parser, source-spanned AST and verified stack IR for a bounded Ruby subset. Existing CRuby distribution and 50 tools remain separate. [Try the compiler](runtime/frontend/omc.rb) · [Regression tests](runtime/test/frontend_test.rb).
