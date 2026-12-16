#!/usr/bin/env bash
set -euo pipefail
runtime="$1"
export PATH="$(dirname "$runtime"):$PATH"
"$runtime" -S gem install minitest -v 5.27.0 --no-document
"$runtime" -S gem install csv -v 3.3.7 --no-document
"$runtime" -S gem install sqlite3 -v 2.10.2 --no-document
"$runtime" runtime/test/overlay_test.rb
"$runtime" runtime/test/native_contract.rb
"$runtime" --yjit --yjit-call-threshold=1 --yjit-stats runtime/test/yjit_contract.rb
for test in test/core_test.rb test/advanced_test.rb test/final_test.rb test/software_test.rb test/software_v2_test.rb test/software_v3_test.rb test/desktop_bridge_test.rb test/sqlite_suite_contract.rb test/sqlite_v3_contract.rb; do
  "$runtime" -Ilib "$test"
done
"$runtime" -Ilib -rcryopg/software/registry -e 'abort unless CryoPG::Software::Registry::TOOLS.size == 50'
"$runtime" -Ilib exe/cryo-software hex encode Ruby
"$runtime" -Ilib exe/cryo-ruby health
