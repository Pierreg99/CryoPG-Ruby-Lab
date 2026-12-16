# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "open3"
require "rbconfig"
require "tempfile"
require_relative "../frontend/compiler"

class FrontendTest < Minitest::Test
  F = RubyOM::Frontend

  def compile(source)
    F::Compiler.new.compile(source)
  end

  def error(code, source)
    exception = assert_raises(F::Error) { compile(source) }
    assert_equal code, exception.code
    assert exception.span[:start][:line] >= 1
    exception
  end

  def test_precedence_and_exact_ir
    result = compile("2 + 3 * 4")
    ast = result[:ast][:statements].first
    assert_equal "+", ast[:operator]
    assert_equal "*", ast[:right][:operator]
    assert_equal [["const", [2]], ["const", [3]], ["const", [4]], ["binary", ["*"]], ["binary", ["+"]], ["return", []]],
                 result[:ir][:instructions].map { |i| [i[:op], i[:args]] }
    assert_equal 3, result[:ir][:max_stack]
  end

  def test_associativity
    ast = compile("8 - 3 - 1")[:ast][:statements].first
    assert_equal "-", ast[:left][:operator]
    assert_equal 1, ast[:right][:value]
  end

  def test_locals_and_statement_values
    ir = compile("a = 3; a = a + 1\n-a")[:ir]
    assert_equal %w[const store drop load const binary store drop load unary return], ir[:instructions].map { |i| i[:op] }
    assert_equal 2, ir[:max_stack]
  end

  def test_literal_types_and_group
    result = compile("(true == false); nil")
    assert_equal "group", result[:ast][:statements].first[:type]
    assert_equal [true, false, nil], result[:ir][:instructions].select { |i| i[:op] == "const" }.map { |i| i[:args].first }
  end

  def test_spans_crlf_and_utf8_comment
    result = compile("# café\r\n  x = 7\nx")
    start = result[:ast][:statements].first[:span][:start]
    assert_equal({ offset: "# café\r\n  ".bytesize, line: 2, column: 3 }, start)
    assert_equal 3, result[:ast][:statements].last[:span][:start][:line]
  end

  def test_empty_program
    assert_equal %w[const return], compile("# comment")[:ir][:instructions].map { |i| i[:op] }
  end

  def test_syntax_errors
    error("expected_close", "(1 + 2")
    error("expected_expression", "1 +")
    error("expected_separator", "1 2")
    error("unexpected_character", "1 ** 2".sub("**", "@"))
    error("undefined_local", "a + 2")
    error("integer_format", "012")
    error("encoding", "\xff".b)
  end

  def test_bounded_inputs
    error("source_limit", " " * (F::MAX_BYTES + 1))
    error("integer_limit", "9" * 129)
    error("token_limit", "1;" * 1_100)
    error("depth_limit", "(" * 80 + "1" + ")" * 80)
    error("depth_limit", (["1"] * 100).join("+"))
  end

  def test_ir_verifier_negative_cases
    valid = compile("1 + 2")[:ir]
    assert_raises(ArgumentError) { F::Verifier.verify(valid.merge(version: 2)) }
    assert_raises(ArgumentError) { F::Verifier.verify(valid.merge(instructions: [{ op: "drop", args: [] }, { op: "return", args: [] }])) }
    assert_raises(ArgumentError) { F::Verifier.verify(valid.merge(instructions: [{ op: "load", args: ["x"] }, { op: "return", args: [] }])) }
    assert_raises(ArgumentError) { F::Verifier.verify(valid.merge(instructions: valid[:instructions][0...-1])) }
    assert_raises(ArgumentError) { F::Verifier.verify(valid.merge(instructions: [{ op: "exec", args: [] }, { op: "return", args: [] }])) }
  end

  def test_seeded_mutation_regression
    rng = Random.new(30_003)
    alphabet = "ab012+-*/%()=; \n!@".chars
    250.times do
      input = Array.new(rng.rand(1..80)) { alphabet.sample(random: rng) }.join
      begin
        result = compile(input)
        assert_equal result[:ir][:max_stack], F::Verifier.verify(result[:ir])
      rescue F::Error => exception
        assert_kind_of String, exception.code
      end
    end
  end

  def test_cli_json_and_nonzero_error
    cli = File.expand_path("../frontend/omc.rb", __dir__)
    Tempfile.create(["om-source", ".rb"]) do |file|
      file.write("1 + 2")
      file.flush
      stdout, stderr, status = Open3.capture3(RbConfig.ruby, cli, file.path)
      assert status.success?, stderr
      assert_equal 1, JSON.parse(stdout).fetch("version")
      file.rewind
      file.truncate(0)
      file.write("1 +")
      file.flush
      stdout, stderr, status = Open3.capture3(RbConfig.ruby, cli, file.path)
      assert_equal 2, status.exitstatus
      assert_empty stdout
      assert_equal "expected_expression", JSON.parse(stderr).fetch("error").fetch("code")
    end
  end
end
