#!/usr/bin/env bash
set -euo pipefail
umask 022
root="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:-$root/build/ruby-om}"
jobs="${OM_BUILD_JOBS:-2}"
[[ "$jobs" =~ ^[1-4]$ ]] || { echo "OM_BUILD_JOBS must be 1..4" >&2; exit 2; }
[[ "$(uname -s)" == Linux ]] || { echo "Wave 01 source build supports Linux only" >&2; exit 2; }
[[ ! -e "$work" && ! -L "$work" ]] || { echo "Build destination already exists" >&2; exit 2; }
mkdir -p "$work"
work="$(cd "$work" && pwd)"
version="$(ruby -rjson -e 'puts JSON.parse(File.read(ARGV[0])).fetch("version")' "$root/runtime/upstream.json")"
url="$(ruby -rjson -e 'puts JSON.parse(File.read(ARGV[0])).fetch("archive")' "$root/runtime/upstream.json")"
digest="$(ruby -rjson -e 'puts JSON.parse(File.read(ARGV[0])).fetch("sha256")' "$root/runtime/upstream.json")"
archive="$work/upstream.tar.gz"
curl --fail --location --proto '=https' --proto-redir '=https' --retry 2 --connect-timeout 20 --max-time 180 "$url" -o "$archive"
printf '%s  %s\n' "$digest" "$archive" | sha256sum --check
tar -xzf "$archive" -C "$work" --no-same-owner
source="$work/ruby-$version"
ruby "$root/runtime/patch.rb" "$source"
prefix="$work/prefix"
(
  cd "$source"
  ./configure --prefix="$prefix" --enable-yjit --disable-install-doc
  make -j"$jobs"
  make install
) 2>&1 | tee "$work/build.log"
runtime="$prefix/bin/ruby"
libdir="$("$runtime" -rrbconfig -e 'print RbConfig::CONFIG.fetch("rubylibdir")')"
mkdir -p "$prefix/share/ruby-om/licenses"
cp "$root/runtime/stdlib/ruby_om.rb" "$libdir/ruby_om.rb"
cp "$root/runtime/omctl.rb" "$prefix/share/ruby-om/omctl.rb"
cp "$root/runtime/upstream.json" "$prefix/share/ruby-om/upstream.json"
cp "$source/COPYING" "$source/BSDL" "$source/LEGAL" "$prefix/share/ruby-om/licenses/"
ln -s ruby "$prefix/bin/ruby-om"
cp "$root/runtime/omctl" "$prefix/bin/omctl"
chmod +x "$prefix/bin/omctl"
"$runtime" --disable-gems -e 'abort "unpatched runtime" unless RubyOM::PATCH_REVISION == 2'
"$prefix/bin/ruby-om" --version
"$prefix/bin/omctl" info

"$runtime" "$root/runtime/build_manifest.rb" "$root" "$work"
