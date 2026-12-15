#!/usr/bin/env sh
set -eu
[ "$(uname -s)" = Darwin ] || { echo "macOS required" >&2; exit 2; }
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec ruby "$base/install.rb" "${1:-$HOME/Library/Application Support/CryoPG/RubySuiteV3}"
