# Ruby Engineering Masterclass — EN

Learning path: read the module, run examples, change an input and add a test. External services are optional.

## 1. Core

Source: [core](../../lib/cryopg/core.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 2. Web

Source: [web](../../lib/cryopg/web.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 3. API

Source: [api](../../lib/cryopg/api.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 4. Automation

Source: [automation](../../lib/cryopg/automation.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 5. Agents & Bots

Source: [agents](../../lib/cryopg/agents.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 6. Data

Source: [data](../../lib/cryopg/data.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 7. Gem SDK

Source: [version](../../lib/cryopg/version.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 8. Security

Source: [security](../../lib/cryopg/security.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 9. Performance

Source: [performance](../../lib/cryopg/performance.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 10. Testing

Source: [testing](../../lib/cryopg/testing.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 11. DevOps

Source: [ops](../../lib/cryopg/ops.rb). Exercise: add a positive and a negative test; record expected and observed output.

## 12. Creative

Source: [creative](../../lib/cryopg/creative.rb). Exercise: add a positive and a negative test; record expected and observed output.

## Practice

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

These exercises include concrete acceptance criteria.

| Lab | Exercise | Acceptance |
|---|---|---|
| [Ruby features](../../examples/advanced.rb) | Run refinements, pattern matching and threads | Ruby Lab → ruby-lab; [1,4,9,16,25] |
| [Scheduling](../../lib/cryopg/jobs.rb) | Test due jobs and retries | No duplicate execution for a completed key |
| [LLM](../../lib/cryopg/llm.rb) | Inject mock transport; reject malformed response | No network request in tests |
| [Active Record](../../examples/active_record.rb) | Run an in-memory database | One persisted task |

```sh
ruby examples/advanced.rb
ruby -Ilib test/advanced_test.rb
bundle exec ruby examples/active_record.rb
```


## RUBY-OM compiler engineering lab
Read the [Wave 03 grammar and IR contract](../OM-ULTRA-WAVE-03.md). Compile the sample with `ruby runtime/frontend/omc.rb runtime/frontend/example.om.rb`, inspect AST precedence, byte offsets and stack depth. Change the sample to an undefined local and verify exit 2; then run `ruby runtime/test/frontend_test.rb`. Exercise: extend the grammar only with a documented precedence rule, exact IR fixture and negative regression. A compiler frontend is not a complete VM.
