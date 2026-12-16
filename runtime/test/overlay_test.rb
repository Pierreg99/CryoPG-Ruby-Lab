require "minitest/autorun"
require "tmpdir"
require_relative "../patch"
require_relative "../stdlib/ruby_om"
class OMOverlayTest < Minitest::Test
  FIXTURE = <<~'C'
    const char ruby_description[] =
        "ruby " RUBY_VERSION RUBY_PATCHLEVEL_STR;
    void
    Init_version(void)
    {
        rb_provide("ruby2_keywords.rb");
    }
  C
  def test_native_overlay
    patched = OMSourcePatch.transform(FIXTURE)
    assert_includes patched, '"ruby-om " RUBY_VERSION'
    assert_includes patched, 'rb_define_singleton_method(om, "byte_stats"'
    assert_includes patched, 'rb_define_singleton_method(om, "byte_histogram"'
    assert_raises(ArgumentError) { OMSourcePatch.transform(patched) }
    assert_raises(ArgumentError) { OMSourcePatch.transform("unrecognized source") }
  end
  def test_compiler_does_not_execute
    result = RubyOM::Compiler.inspect_source('raise "must not run"')
    assert_includes result[:disassembly], "raise"
    assert_raises(SyntaxError) { RubyOM::Compiler.inspect_source("def") }
  end
  def test_package_integrity
    Dir.mktmpdir do |dir|
      file = File.join(dir,"fixture")
      File.write(file,"abc")
      assert RubyOM::Package.verify(file,Digest::SHA256.hexdigest("abc"))[:verified]
      refute RubyOM::Package.verify(file,"0"*64)[:verified]
      assert_raises(ArgumentError) { RubyOM::Package.verify(file,"bad") }
    end
  end
  def test_manifest
    Dir.mktmpdir do |dir|
      file = File.join(dir,"fixture")
      File.write(file,"abc")
      record = JSON.parse(JSON.generate(RubyOM::Package.manifest(file)))
      assert RubyOM::Package.verify_manifest(file,record)[:verified]
      File.write(file,"def")
      refute RubyOM::Package.verify_manifest(file,record)[:verified]
      assert_raises(ArgumentError) { RubyOM::Package.verify_manifest(file,{}) }
    end
  end
  def test_histogram_fallback
    assert_equal 2,RubyOM::Bytes.histogram("aba")[97]
    assert_equal 3,RubyOM::Bytes.histogram("aba").sum
    assert_raises(TypeError) { RubyOM::Bytes.histogram(7) }
  end
  def test_prism_diagnostics
    good = RubyOM::Compiler.diagnostics("x = 1")
    assert good[:success]
    assert_equal :program_node,good[:ast_type]
    bad = RubyOM::Compiler.diagnostics("def")
    refute bad[:success]
    assert_equal 1,bad[:errors].first[:line]
    assert_equal "ruby-om-diagnostics-v1",bad[:format]
  end
  def test_policy
    assert_equal ["--yjit"],RubyOM::Policy.flags("jit")
    assert_raises(ArgumentError) { RubyOM::Policy.flags("unknown") }
  end
end
