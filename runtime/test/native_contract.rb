require "minitest/autorun"
require "ruby_om"
class NativeContract < Minitest::Test
  def test_native_identity
    assert_equal "RUBY-OM ULTRA",RubyOM::DISTRIBUTION
    assert_equal 1,RubyOM::PATCH_REVISION
    assert_equal "ruby",RUBY_ENGINE
    assert_equal "3.4.13",RUBY_VERSION
    assert_includes RUBY_DESCRIPTION,"ruby-om"
    assert RubyOM::SDK.info[:native]
  end
  def test_native_byte_stats
    ["", "Ruby", "Grüße", "\x00\xff".b].each do |text|
      assert_equal [text.bytesize,text.bytes.sum],RubyOM.byte_stats(text)
    end
    assert_raises(TypeError) { RubyOM.byte_stats(7) }
  end
  def test_native_compiler
    assert_includes RubyOM::Compiler.inspect_source("1 + 2")[:disassembly],"opt_plus"
  end
end
