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

DE: Rails/Sinatra nur lokal starten; für Discord-Livebetrieb Token und Berechtigungen selbst konfigurieren. Der KI-Planer ist deterministisch, keine echte LLM-Anbindung. Keine öffentliche Bereitstellung ohne gesondertes Sicherheitsreview.
