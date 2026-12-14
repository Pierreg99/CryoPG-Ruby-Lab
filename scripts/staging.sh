#!/usr/bin/env bash
set -euo pipefail
export RACK_ENV=development
bundle exec rackup apps/rails/config.ru -s puma -o 127.0.0.1 -p 3099 > staging.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..30}; do
  if curl --fail --silent http://127.0.0.1:3099/health > staging-health.json; then
    ruby -rjson -e 'abort unless JSON.parse(File.read("staging-health.json"))["status"] == "ok"'
    exit 0
  fi
  sleep 1
done
cat staging.log
exit 1
