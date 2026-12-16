# RUBY-OM ULTRA — 100 phases / 100 Phasen

Statuses: SOURCE = implementation or test configured, no completed execution implied. PLANNED = not implemented. An upstream capability is not an OM-specific optimization. Reconcile each phase against exact CI evidence. The 50 tools remain on the V3 baseline.

| Phase | Domain | Acceptance objective | Status |
|---|---|---|---|
| 001 | Upstream and build | Pin upstream source archive and SHA-256 | SOURCE |
| 002 | Upstream and build | Verify upstream licensing and notices | SOURCE |
| 003 | Upstream and build | Create deterministic C source overlay | SOURCE |
| 004 | Upstream and build | Build Linux interpreter | SOURCE |
| 005 | Upstream and build | Install isolated runtime prefix | SOURCE |
| 006 | Upstream and build | Native branding and engine ABI compatibility | SOURCE |
| 007 | Upstream and build | Native byte-statistics primitive | SOURCE |
| 008 | Upstream and build | Negative source-patch tests | SOURCE |
| 009 | Upstream and build | Reproducible build manifest | SOURCE |
| 010 | Upstream and build | Upstream security-update procedure | PLANNED |
| 011 | Interpreter and language | Upstream parser compatibility | SOURCE |
| 012 | Interpreter and language | Ruby language conformance fixtures | SOURCE |
| 013 | Interpreter and language | YARV bytecode compatibility | PLANNED |
| 014 | Interpreter and language | Exception and backtrace regression | SOURCE |
| 015 | Interpreter and language | Thread and fiber semantics | SOURCE |
| 016 | Interpreter and language | Ractor compatibility | SOURCE |
| 017 | Interpreter and language | C extension ABI fixtures | PLANNED |
| 018 | Interpreter and language | Encoding and Unicode regression | SOURCE |
| 019 | Interpreter and language | Optional language extension RFC | PLANNED |
| 020 | Interpreter and language | Parser mutation and fuzz regression | SOURCE |
| 021 | JIT and performance | Build upstream YJIT | SOURCE |
| 022 | JIT and performance | Observe actual JIT compilation | SOURCE |
| 023 | JIT and performance | JIT interpreter differential tests | SOURCE |
| 024 | JIT and performance | Performance benchmark baseline | PLANNED |
| 025 | JIT and performance | Memory and GC measurements | PLANNED |
| 026 | JIT and performance | CPU feature detection | PLANNED |
| 027 | JIT and performance | JIT fallback behavior | SOURCE |
| 028 | JIT and performance | JIT optimization proposal | PLANNED |
| 029 | JIT and performance | JIT performance regression budget | PLANNED |
| 030 | JIT and performance | Independent optimization verification | PLANNED |
| 031 | Compiler | ISeq compiler diagnostics | SOURCE |
| 032 | Compiler | Syntax error handling | SOURCE |
| 033 | Compiler | Versioned diagnostic format | SOURCE |
| 034 | Compiler | Source maps and locations | SOURCE |
| 035 | Compiler | Compiler command line | SOURCE |
| 036 | Compiler | AST inspection | SOURCE |
| 037 | Compiler | IR research specification | SOURCE |
| 038 | Compiler | Bytecode verification policy | SOURCE |
| 039 | Compiler | Cross-version incompatibility tests | PLANNED |
| 040 | Compiler | Compiler profiling | PLANNED |
| 041 | Extended standard library | Distribution SDK metadata | SOURCE |
| 042 | Extended standard library | Native byte utility facade | SOURCE |
| 043 | Extended standard library | Streaming data helpers | PLANNED |
| 044 | Extended standard library | Filesystem capability contracts | PLANNED |
| 045 | Extended standard library | Encoding helpers | SOURCE |
| 046 | Extended standard library | Structured logging | PLANNED |
| 047 | Extended standard library | Concurrency helpers | PLANNED |
| 048 | Extended standard library | Archive tools | PLANNED |
| 049 | Extended standard library | Desktop SDK adapter | PLANNED |
| 050 | Extended standard library | Standard library compatibility review | PLANNED |
| 051 | Security | Explicit runtime profiles | SOURCE |
| 052 | Security | Local SHA-256 integrity verification | SOURCE |
| 053 | Security | Tamper negative tests | SOURCE |
| 054 | Security | Threat model | PLANNED |
| 055 | Security | Dependency inventory | PLANNED |
| 056 | Security | SBOM generation | PLANNED |
| 057 | Security | Vulnerability update policy | PLANNED |
| 058 | Security | Process isolation design | PLANNED |
| 059 | Security | Unprivileged sandbox execution tests | PLANNED |
| 060 | Security | Independent security review | PLANNED |
| 061 | Package manager | RubyGems interoperability | SOURCE |
| 062 | Package manager | Bundler frozen replay | PLANNED |
| 063 | Package manager | Package identity specification | SOURCE |
| 064 | Package manager | Local package manifest | SOURCE |
| 065 | Package manager | Signature trust model | PLANNED |
| 066 | Package manager | Signature verification | PLANNED |
| 067 | Package manager | Dependency resolver contract | PLANNED |
| 068 | Package manager | Offline package cache | PLANNED |
| 069 | Package manager | Atomic package install and rollback | PLANNED |
| 070 | Package manager | Release repository policy | PLANNED |
| 071 | Native platforms | Linux x86_64 execution | SOURCE |
| 072 | Native platforms | Linux ARM64 build | PLANNED |
| 073 | Native platforms | Linux ARM64 execution | PLANNED |
| 074 | Native platforms | macOS ARM64 build | PLANNED |
| 075 | Native platforms | macOS x86_64 build | PLANNED |
| 076 | Native platforms | Windows x64 native build | PLANNED |
| 077 | Native platforms | Windows ARM64 feasibility | PLANNED |
| 078 | Native platforms | Android ABI feasibility | PLANNED |
| 079 | Native platforms | Portable distribution archive | PLANNED |
| 080 | Native platforms | Signed installer acceptance | PLANNED |
| 081 | Studio and suite | Retain all 50 program sources | SOURCE |
| 082 | Studio and suite | Core software regression on OM runtime | SOURCE |
| 083 | Studio and suite | SQLite suite on OM runtime | SOURCE |
| 084 | Studio and suite | Web Studio on OM runtime | PLANNED |
| 085 | Studio and suite | Linux desktop Tk on OM runtime | PLANNED |
| 086 | Studio and suite | Runtime selector UI | PLANNED |
| 087 | Studio and suite | Compiler inspector UI | PLANNED |
| 088 | Studio and suite | JIT statistics UI | PLANNED |
| 089 | Studio and suite | Package verification UI | PLANNED |
| 090 | Studio and suite | Native platform GUI acceptance | PLANNED |
| 091 | Release and governance | Versioned distribution roadmap | SOURCE |
| 092 | Release and governance | DE/EN build and SDK guide | SOURCE |
| 093 | Release and governance | CI build evidence artifact | SOURCE |
| 094 | Release and governance | License review for redistribution | PLANNED |
| 095 | Release and governance | Independent compatibility review | PLANNED |
| 096 | Release and governance | Reproducibility comparison | PLANNED |
| 097 | Release and governance | Performance claim review | PLANNED |
| 098 | Release and governance | Release signing | PLANNED |
| 099 | Release and governance | Owner approval | PLANNED |
| 100 | Release and governance | Published release with rollback | PLANNED |

Wave 01: bounded source overlay, Linux CRuby/YJIT build, SDK, compiler diagnostics and verification command. No independent parser, VM, custom JIT optimization or certified production sandbox is claimed. Wave 02 prioritizes build results and upstream language conformance, then native platforms.

Wave 02: native histogram, build provenance, language differential fixtures (interpreter / YJIT / stock Ruby), Prism diagnostics with locations, package manifest. 41 phases source/config present; 59 planned. These are bounded fixtures, not complete Ruby conformance or reproducible-build certification. Wave 01 CI evidence: 49446347321, revision 1. Wave 02 acceptance requires its own CI.

Wave 03: phases 020, 037 and 038 now have bounded independent frontend mutation tests, IR specification and structural verification. 44/100 source/config present; 56 planned. Existing 41 source phases remain subject to exact revision acceptance. Full Ruby parser fuzzing, executable bytecode and independent VM remain open. [Wave 03 evidence](OM-ULTRA-WAVE-03.md).
