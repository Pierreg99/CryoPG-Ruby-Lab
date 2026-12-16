require "minitest/autorun"
require "tmpdir"
require "stringio"
require "open3"
require "rbconfig"
require_relative "../lib/cryopg/software/cli"
class SoftwareV2Test < Minitest::Test
  def setup = @dir = Dir.mktmpdir
  def teardown = FileUtils.remove_entry(@dir)
  def invoke(*args, expected: 0)
    out, err = StringIO.new, StringIO.new
    status = CryoPG::Software::CLI.run(["--data-dir", @dir, *args], out: out, err: err)
    assert_equal expected, status, err.string
    expected == 0 ? JSON.parse(out.string) : err.string
  end
  def test_registry
    assert_equal 50, CryoPG::Software::Registry::TOOLS.size
    CryoPG::Software::Registry::TOOLS.each_key { |name| assert File.file?(File.expand_path("../software/#{name}.rb", __dir__)) }
  end
  def test_json
    assert_equal({"a"=>1}, JSON.parse(invoke("jsonfmt", "format", '{"a":1}')["formatted"]))
    invoke("jsonfmt", "format", "{", expected: 2)
  end
  def test_yaml
    assert_equal({"name"=>"Ruby"}, invoke("yamlcheck", "validate", "name: Ruby")["data"])
    invoke("yamlcheck", "validate", "--- !ruby/object:Object {}", expected: 2)
  end
  def test_base64
    encoded = invoke("base64", "encode", "Grüße")["encoded"]
    assert_equal "Grüße", invoke("base64", "decode", encoded)["decoded"]
    invoke("base64", "decode", "?", expected: 2)
  end
  def test_checksum
    path = File.join(@dir, "test.txt")
    File.write(path, "abc")
    assert_equal Digest::SHA256.hexdigest("abc"), invoke("checksum", "file", path)["sha256"]
  end
  def test_uuid
    ids = invoke("uuid", "generate", "3")["uuids"]
    assert_equal 3, ids.uniq.size
    assert_match(/\A[0-9a-f-]{36}\z/, ids.first)
    invoke("uuid", "generate", "101", expected: 2)
  end
  def test_text
    assert_equal 2, invoke("textstats", "count", "hello world")["words"]
  end
  def test_diff
    assert_equal [{"line"=>2,"old"=>"b","new"=>"c"}], invoke("diff", "compare", "a\nb", "a\nc")["changes"]
  end
  def test_url
    assert_equal "a + b", invoke("urlcodec", "decode", invoke("urlcodec", "encode", "a + b")["encoded"])["decoded"]
  end
  def test_regex
    assert_equal ["12"], invoke("regex", "match", "(\\d+)", "a12")["captures"]
    invoke("regex", "match", "[", "a", expected: 2)
  end
  def test_password
    assert_equal 24, invoke("password", "generate", "24")["password"].size
    invoke("password", "generate", "2", expected: 2)
  end
  def test_diskusage
    File.write(File.join(@dir, "a"), "abc")
    assert_equal 3, invoke("diskusage", "report", @dir)["bytes"]
  end
  def test_duplicates
    %w[a b].each { |n| File.write(File.join(@dir, n), "abc") }
    File.write(File.join(@dir, "c"), "xyz")
    assert_equal 2, invoke("duplicates", "report", @dir)["groups"].first["paths"].size
  end
  def test_sysinfo
    assert_equal RUBY_VERSION, invoke("sysinfo", "report")["ruby"]
  end
  def test_envcheck
    ENV["CRYO_TEST_SECRET"] = "never return me"
    result = invoke("envcheck", "check", "CRYO_TEST_SECRET")
    assert_equal({"name"=>"CRYO_TEST_SECRET","present"=>true}, result)
  ensure
    ENV.delete("CRYO_TEST_SECRET")
  end
  def test_pipeline
    assert_equal "CBA", invoke("pipeline", "run", "trim,upper,reverse", " abc ")["result"]
    invoke("pipeline", "run", "shell", "echo", expected: 2)
  end
  def test_unitcalc
    assert_in_delta 1000, invoke("unitcalc", "convert", "1", "km", "m")["value"], 0.001
    assert_in_delta 32, invoke("unitcalc", "convert", "0", "C", "F")["value"], 0.001
    invoke("unitcalc", "convert", "-1", "K", "C", expected: 2)
  end
  def test_wrapper_process
    out, err, status = Open3.capture3(RbConfig.ruby, File.expand_path("../software/textstats.rb", __dir__), "count", "a b")
    assert status.success?, err
    assert_equal 2, JSON.parse(out)["words"]
  end
end
