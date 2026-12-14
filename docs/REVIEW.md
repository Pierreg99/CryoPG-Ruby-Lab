# Review checklist / Prüfprotokoll
| Area | Evidence to inspect |
|---|---|
| Advanced | [Tests](../test/advanced_test.rb), error propagation and thread output ordering |
| Web | [Rack integration](../test/integration_contract.rb), escaped inputs, loopback only |
| API | [GraphQL tests](../test/integration_contract.rb), invalid requests and complexity bounds |
| Agents | [Advanced tests](../test/advanced_test.rb) and [rate limits](../test/final_test.rb); no tool execution |
| Automation | [Advanced tests](../test/advanced_test.rb), in-memory retry/idempotency only |
| Security | [Security policy](../SECURITY.md), dependency audit and Brakeman; no production authorization |
| CI | [Workflow](../.github/workflows/ci.yml) and exact GitHub run SHA |
| PR | Reviewer must inspect diff; no independent approval is implied |
DE: Status anhand tatsächlicher CI-Logs festhalten. Externe Dienste und produktive Freigabe bleiben gesonderte Entscheidungen.
