# RUBY-OM ULTRA — Master Wave 03

## Scope and integration recovery / Umfang und Wiederherstellung

Main at 0f07d1a26d1507df7ee7873c7ab7ddadd0b4da25 retained the 50 program sources but omitted 17 runtime files from the merged stacked PR #6. The original blob IDs and modes from 29fb947b293bff44763ad1af16d92d879724eebf are restored; README and gitignore are reconciled rather than replacing the software suite. PR #6 Wave 02 head 32ac549780533e48adbe02edb20616806b0b998c had successful Actions runs 49447174017 (2 jobs) and 49447174021 (11 jobs). Those results are historical; this revision requires fresh CI. No merge or release performed by this wave.

## Independent frontend v1

The implementation uses only Ruby standard library StringScanner and JSON; it does not call Prism, Ripper, eval, RubyVM or CRuby's parser for the input language. The host Ruby executes the frontend itself. This is a deliberately small Ruby-like subset, not a compatible replacement for the existing CRuby distribution.

    program   := separators? (statement (separators statement)* separators?)?
    statement := identifier "=" expression | expression
    expression := Pratt precedence parser (see parser.rb)
    atom      := decimal_integer | true | false | nil | identifier | "(" expression ")"

ASCII local identifiers, integer literals without leading zeros, comments, spaces/tabs, LF/CRLF and semicolons are supported. Binary precedence from low to high: equality, comparison, additive, multiplicative; unary + and - bind strongest. Binary operators associate left. Assignments are statements only; locals must be assigned before reading. No strings, interpolation, methods, classes, blocks, control flow, newline continuation, Unicode identifiers, or Ruby's full lexical ambiguities. No runtime typechecking yet: the frontend emits operations rather than executing them.

## Source and IR contract

Tokens and AST nodes carry half-open byte offsets, 1-based lines and byte columns. The AST records node depth. Version 1 JSON envelope includes AST and versioned stack IR with source spans. Opcodes: const, load, store (preserves assigned value), unary, binary, drop, return. Empty program produces nil. A structural verifier checks supported opcode/operand shape, known locals, stack underflow, one terminal return, and maximum stack size. This is not a loader or security sandbox; execution, serialization trust validation and runtime types are deferred.

Limits: UTF-8 input, 64 KiB, 2048 tokens including EOF, 128 decimal digits, 40 expression/AST nesting. Syntax/semantic errors exit 2 and emit structured JSON to stderr; file I/O exits 1. No input evaluation or network calls.

## Run / Ausführen

```sh
ruby runtime/frontend/omc.rb runtime/frontend/example.om.rb
ruby runtime/test/frontend_test.rb
```

Tests cover exact IR, precedence, associativity, assignments, literals, spans, malformed syntax, undefined locals, limits, verifier failures, seeded mutation cases and subprocess CLI status. Existing CI gates remain enabled, frontend tests are added to the Ruby 3.3/3.4 platform matrix and overlay gate. CI results for this revision: NOT_RUN at authoring; inspect the PR checks.

## Next bounded phases

1. VM with explicit value semantics, instruction budget and Ruby differential fixtures.
2. Branches, control-flow graph, functions, call frames and verifier dataflow.
3. Heap/GC, exception semantics and compatibility expansion.
4. Native platform builds, security review, performance evidence and release gates.

DE: Eigenständiger Lexer, Pratt-Parser, AST und Stack-IR ohne Aufruf des Ruby-Parsers für Eingabeprogramme. Nur der dokumentierte Sprachumfang wird akzeptiert. Die 50 vorhandenen Anwendungen nutzen weiterhin CRuby. Noch keine eigene vollständige VM, kein JIT und keine vollständige Ruby-Kompatibilität. Die folgenden Wellen benötigen eigenständige Abnahmen.

[Roadmap](OM-ULTRA-ROADMAP.md) · [Runtime](OM-ULTRA.md) · [Frontend source](../runtime/frontend/compiler.rb) · [Tests](../runtime/test/frontend_test.rb)
