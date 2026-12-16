#!/usr/bin/env sh
set -eu
[ "$(uname -s)" = Linux ] || { echo "Linux required" >&2; exit 2; }
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec ruby "$base/install.rb" "${1:-$HOME/.local/share/cryopg-ruby-suite-v3}"
