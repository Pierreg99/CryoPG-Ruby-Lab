#!/usr/bin/env bash
set -euo pipefail
runtime="$1"
work="$2"
mkdir -p "$work"
"$runtime" --disable-yjit runtime/test/language_fixtures.rb > "$work/interpreter.json"
"$runtime" --yjit --yjit-call-threshold=1 runtime/test/language_fixtures.rb > "$work/jit.json"
cmp "$work/interpreter.json" "$work/jit.json"
ruby --disable-yjit runtime/test/language_fixtures.rb > "$work/upstream.json"
cmp "$work/interpreter.json" "$work/upstream.json"
"$runtime" -rjson -e 'r=JSON.parse(File.read(ARGV[0])); abort "fixture mismatch" unless r.fetch("pattern")==["Ruby",3,4] && r.fetch("hot")==[4950] && r.fetch("ractor")==10 && r.fetch("unicode")==[5,7,"é"] && r.fetch("gc")==4950; puts "Language differential: #{r.size} fixture groups agree"' "$work/interpreter.json"
