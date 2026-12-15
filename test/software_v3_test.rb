require "minitest/autorun"
require "tmpdir"
require "stringio"
require_relative "../lib/cryopg/software/cli"
class SoftwareV3Test < Minitest::Test
  def invoke(*args, expected: 0)
    out,err = StringIO.new,StringIO.new
    assert_equal expected,CryoPG::Software::CLI.run(args,out:out,err:err),err.string
    expected.zero? ? JSON.parse(out.string) : err.string
  end
  def test_hex
    assert_equal "Ruby",invoke("hex","decode",invoke("hex","encode","Ruby")["hex"])["text"]
    invoke("hex","decode","g",expected:2)
  end
  def test_slug
    assert_equal "hello-world",invoke("slug","make"," Hello World! ")["slug"]
  end
  def test_wordfreq
    assert_equal 2,invoke("wordfreq","count","Ruby ruby Go")["words"]["ruby"]
  end
  def test_linefilter
    assert_equal ["ruby"],invoke("linefilter","match","ru","go\nruby")["lines"]
  end
  def test_mdtoc
    assert_equal "hello-world",invoke("mdtoc","extract","# Hello World\n\n```\n# hidden\n```")["headings"].first["slug"]
    assert_equal 1,invoke("mdtoc","extract","# yes\n```\n# no\n```")["headings"].size
  end
  def test_html
    assert_equal "<a>",invoke("htmlcodec","unescape",invoke("htmlcodec","escape","<a>")["text"])["text"]
  end
  def test_timestamp
    assert_equal "1970-01-01T00:00:00Z",invoke("timestamp","fromunix","0")["utc"]
    assert_equal 0,invoke("timestamp","tounix","1970-01-01T01:00:00+01:00")["seconds"]
  end
  def test_dates
    assert_equal 2,invoke("datecalc","days","2024-02-28","2024-03-01")["days"]
    assert_equal "2024-02-29",invoke("datecalc","add","2024-02-28","1")["date"]
  end
  def test_color
    assert_equal [255,0,16],invoke("color","rgb","#FF0010")["rgb"]
    assert_equal "#FF0010",invoke("color","hex","255","0","16")["hex"]
    invoke("color","hex","256","0","0",expected:2)
  end
  def test_stats
    assert_equal 2.0,invoke("statistics","summary","1,2,3")["mean"]
  end
  def test_versions
    assert_equal 1,invoke("semver","compare","1.10.0","1.2.0")["comparison"]
  end
  def test_json_pointer
    assert_equal 7,invoke("jsonquery","get",'{"a/b":[7]}',"/a~1b/0")["value"]
    invoke("jsonquery","get","[]","/1",expected:2)
  end
  def test_merge
    assert_equal({"a"=>2,"b"=>3},invoke("jsonmerge","merge",'{"a":1}','{"a":2,"b":3}')["merged"])
  end
  def test_csv
    assert_equal [{"a"=>"1","b"=>"2"}],invoke("csvtext","convert","a,b\n1,2\n")["rows"]
  end
  def test_plugin
    manifest = '{"sdk":1,"id":"demo","steps":["trim","upper"]}'
    assert_equal "RUBY",invoke("plugin","run",manifest," ruby ")["result"]
    invoke("plugin","validate",'{"sdk":1,"id":"bad","steps":["shell"]}',expected:2)
    invoke("plugin","validate",'{"sdk":2,"id":"bad","steps":["trim"]}',expected:2)
  end
end
