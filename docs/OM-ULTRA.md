# RUBY-OM ULTRA — Wave 01

A patch-based CRuby distribution. Upstream Ruby 3.4.13 (18 November 2026), official archive SHA-256 in [upstream lock](../runtime/upstream.json). Upstream terms allow redistribution under Ruby or BSD-2-Clause conditions; preserve COPYRIGHT/LEGAL and all dependency notices. The build copies COPYING, BSDL and LEGAL. Distribution license review is still required; no public binary release is approved. Source patch is available in this repository; no full upstream Git fork has been created. Source extraction and compile use the pinned archive, never a floating branch.

## Build / Bauen
```sh
# Linux: Ruby bootstrap, C compiler, make, Rust, curl, tar,
# OpenSSL, YAML, zlib, libffi and other CRuby development libraries required.
bash runtime/build.sh
build/ruby-om/prefix/bin/ruby-om --version
build/ruby-om/prefix/bin/omctl info
bash runtime/test/compatibility.sh "$PWD/build/ruby-om/prefix/bin/ruby"
```
The build refuses an existing output directory and limits compiler parallelism to 1–4 (default 2). Installs only into the build prefix, not system Ruby. Upstream engine and version remain unchanged. The C source overlay changes the description and adds RubyOM.byte_stats (byte length and sum, not a cryptographic checksum).

## Compiler and SDK
```sh
build/ruby-om/prefix/bin/omctl compile software/hex.rb
build/ruby-om/prefix/bin/omctl profile jit
build/ruby-om/prefix/bin/ruby-om --yjit -r ruby_om -e 'p RubyOM::SDK.info'
```
Compiler is a diagnostic frontend to upstream CRuby ISeq, not a new compiler backend. YJIT is upstream Rust JIT; its actual compilation is gated by CI. Profiles are flags, not a sandbox. Package verify checks integrity against a caller-trusted SHA-256, not publisher identity; no automatic installation or untrusted code execution. Standard library extension is opt-in and does not monkey-patch Ruby.

DE: Quellcode-Overlay statt vollständigem Git-Fork. Unveränderte Ruby-Syntax, eigene native Kennung und C-Funktion. Die bisherige Software-Suite bleibt erhalten. Linux-Build und Tests werden in CI überprüft; andere native Runtime-Plattformen sind geplant. Keine eigene JIT-Optimierung, kein eigener VM-Kern und keine signierte Veröffentlichung behauptet. Keine kostenpflichtigen API-Aufrufe.

[100 phases](OM-ULTRA-ROADMAP.md) · [Software Suite V3](SOFTWARE-V3.md) · [CI](../.github/workflows/om-runtime.yml)

## Wave 02 / Revision 2
Native byte histogram: `RubyOM.byte_histogram("aba")[97]` returns 2, 256 counters for arbitrary byte strings. SDK fallback supports stock Ruby. `omctl diagnose FILE` emits versioned Prism parser diagnostics with source locations; it does not execute the program. `omctl manifest FILE` and `omctl verify-manifest FILE MANIFEST` verify name, size and digest against caller-trusted metadata, not signatures. Build manifest records upstream/overlay/binary hashes and configure information (not proof of reproducible binaries). Differential tests compare deterministic fixture groups across the patched interpreter, YJIT and stock Ruby. No full language conformance, custom JIT optimization or OS sandbox claim.

DE: Revision 2 ergänzt nativen Byte-Histogramm-Baustein, Build-Provenienz, Parserdiagnosen und Paketmanifest. Differenztests prüfen ausgewählte Sprachsemantik. Kein automatischer Paketdownload, keine Signaturprüfung und keine Veröffentlichung. Die 50 vorhandenen Programme bleiben unverändert.

## Wave 03 — independent subset frontend
[Specification and evidence](OM-ULTRA-WAVE-03.md). Run `ruby runtime/frontend/omc.rb runtime/frontend/example.om.rb` to generate AST and stack IR without executing source. The independent frontend is experimental and separate from the CRuby diagnostic commands.
