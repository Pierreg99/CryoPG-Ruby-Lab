require "minitest/autorun"
require "rack/mock"
require "tmpdir"
require_relative "../lib/cryopg/software/studio"
class GuiV3Contract < Minitest::Test
  def test_all_modules
    modules = CryoPG::Software::GUI.modules
    assert_equal 50, modules.size
    assert_equal 50, modules.map { |m| m.fetch("id") }.uniq.size
    modules.each do |m|
      m.fetch("actions").each do |action,fields|
        assert CryoPG::Software::Registry.valid?(m.fetch("id"),action,fields.size)
      end
    end
    assert_equal ["R","G","B"],CryoPG::Software::GUI.module_for("color").dig("actions","hex").map { |f| f.fetch("key") }
  end
  def test_module_routes
    Dir.mktmpdir do |dir|
      req = Rack::MockRequest.new(CryoPG::Software::Studio.new(dir:dir))
      result = req.get("http://localhost/tool/color?action=hex")
      assert_equal 200,result.status
      assert_includes result.body,"Color Converter"
      assert_includes result.body,'value="color:hex"'
      assert_includes result.body,'name="arg3"'
      assert_equal 404,req.get("http://localhost/tool/checksum").status
      assert_equal 400,req.get("http://localhost/tool/color?action=invalid").status
    end
  end
end
