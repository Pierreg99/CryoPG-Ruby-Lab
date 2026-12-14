# Quick start / Schnellstart
Ruby 3.3+; install Bundler for optional integrations.
```sh
ruby exe/cryo-ruby health
ruby exe/cryo-ruby stats 1 2 3
ruby apps/ai-agents/main.rb
gem install minitest
ruby -Ilib test/core_test.rb
bundle install
bundle exec rackup apps/rails/config.ru -o 127.0.0.1 -p 3000
```
In another terminal: curl http://localhost:3000/health
Sinatra: bundle exec rackup apps/sinatra/config.ru -o 127.0.0.1 -p 3001

Discord: default offline dry run. For live use configure a bot with message content intent and DISCORD_BOT_TOKEN in your environment, then run bundle exec ruby apps/discord-bot/main.rb --live. Never commit tokens.

DE: Rails/Sinatra nur lokal starten; für Discord-Livebetrieb Token und Berechtigungen selbst konfigurieren. Der KI-Planer ist standardmäßig deterministisch; optionaler Live-Adapter siehe unten. Keine öffentliche Bereitstellung ohne gesondertes Sicherheitsreview.

## Optional LLM adapter / Optionale LLM-Anbindung
The default remains offline. For one explicitly authorized API call, configure OPENAI_API_KEY and OPENAI_MODEL in your environment, set CRYO_ALLOW_PAID_API=1, and run ruby apps/ai-agents/main.rb --live "Build an app". This sends the supplied goal to OpenAI and may incur costs. Use only a model supporting JSON response format. The adapter returns plans only; it cannot execute them. The test transport does not call the network.
DE: Nur nach eigener Kosten- und Datenfreigabe aktivieren. Der Adapter führt keine erzeugten Pläne aus.

API contract: https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create
