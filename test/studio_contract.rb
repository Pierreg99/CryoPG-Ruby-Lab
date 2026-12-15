require "minitest/autorun"
require "rack/mock"
require "tmpdir"
require_relative "../lib/cryopg/software/studio"
class StudioContract < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
    @request = Rack::MockRequest.new(CryoPG::Software::Studio.new(dir: @dir))
    @url = "http://localhost"
    @token = @request.get(@url + "/").body[/name="token" value="([^"]+)"/, 1]
  end
  def teardown = FileUtils.remove_entry(@dir)
  def submit(params, origin: @url)
    @request.post(@url + "/run", input: Rack::Utils.build_query(params), "CONTENT_TYPE"=>"application/x-www-form-urlencoded", "HTTP_ORIGIN"=>origin)
  end
  def test_page_and_execution
    assert @token
    result = submit({"token"=>@token,"command"=>"textstats:count","arg1"=>"one two"})
    assert_equal 200, result.status
    assert_includes result.body, "&quot;words&quot;: 2"
  end
  def test_sqlite_and_escape
    result = submit({"token"=>@token,"command"=>"snippets:add","arg1"=>"Test","arg2"=>"<script>alert(1)</script>"})
    assert_equal 200, result.status
    assert_includes result.body, "&lt;script&gt;"
    refute_includes result.body, "<script>alert(1)</script>"
  end
  def test_gates
    assert_equal 403, submit({"token"=>"wrong","command"=>"textstats:count"}).status
    assert_equal 403, submit({"token"=>@token,"command"=>"checksum:file","arg1"=>"/etc/passwd"}).status
    assert_equal 403, submit({"token"=>@token,"command"=>"textstats:count"}, origin: "https://example.org").status
    assert_equal 403, @request.get("http://example.org/").status
  end
end
