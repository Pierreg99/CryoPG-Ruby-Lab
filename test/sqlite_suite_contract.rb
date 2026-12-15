require "minitest/autorun"
require "tmpdir"
require "stringio"
require_relative "../lib/cryopg/software/cli"
class SQLiteSuiteContract < Minitest::Test
  def setup = @dir = Dir.mktmpdir
  def teardown = FileUtils.remove_entry(@dir)
  def invoke(*args, expected: 0)
    out, err = StringIO.new, StringIO.new
    status = CryoPG::Software::CLI.run(["--data-dir", @dir, *args], out: out, err: err)
    assert_equal expected, status, err.string
    expected == 0 ? JSON.parse(out.string) : err.string
  end
  def test_contacts
    row = invoke("contacts","add","Ada","ada@example.org")
    assert_equal [row], invoke("contacts","search","ADA")
    invoke("contacts","add","Bad","bad", expected: 2)
    invoke("contacts","delete",row["id"])
    assert_empty invoke("contacts","list")
  end
  def test_bookmarks
    row = invoke("bookmarks","add","Ruby","https://www.ruby-lang.org/")
    assert_equal [row], invoke("bookmarks","list")
    invoke("bookmarks","add","Bad","javascript:alert(1)", expected: 2)
  end
  def test_snippets
    row = invoke("snippets","add","SQL","' ; DROP TABLE records; --")
    assert_equal [row], invoke("snippets","search","DROP")
  end
  def test_journal
    assert_equal "2026-12-15", invoke("journal","add","2026-12-15","Entry")["date"]
    invoke("journal","add","2026-02-31","Bad", expected: 2)
  end
  def test_timetracker
    invoke("timetracker","add","Ruby","25")
    invoke("timetracker","add","Ruby","35")
    assert_equal 60, invoke("timetracker","summary")["total_minutes"]
    invoke("timetracker","add","Ruby","0", expected: 2)
  end
  def test_reminders
    row = invoke("reminders","add","Review","2026-12-15")
    assert_equal [row], invoke("reminders","due","2026-12-15")
    assert_equal true, invoke("reminders","done",row["id"])["done"]
    assert_empty invoke("reminders","due","2026-12-15")
  end
end
