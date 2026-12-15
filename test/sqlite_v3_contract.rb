require "minitest/autorun"
require "tmpdir"
require "sqlite3"
require "stringio"
require_relative "../lib/cryopg/software/cli"
class SQLiteV3Contract < Minitest::Test
  def setup = @dir = Dir.mktmpdir
  def teardown = FileUtils.remove_entry(@dir)
  def invoke(*args,expected:0)
    out,err=StringIO.new,StringIO.new
    assert_equal expected,CryoPG::Software::CLI.run(["--data-dir",@dir,*args],out:out,err:err),err.string
    expected.zero? ? JSON.parse(out.string) : err.string
  end
  def test_migrate_v2_data
    db=SQLite3::Database.new(File.join(@dir,"suite.sqlite3"))
    db.execute("CREATE TABLE records (kind TEXT NOT NULL,id TEXT PRIMARY KEY,payload TEXT NOT NULL,created_at TEXT NOT NULL)")
    db.execute("INSERT INTO records VALUES (?,?,?,?)",["contacts","old",'{"name":"Ada","email":"a@example.org"}',"2026-01-01"])
    db.close
    assert_equal "old",invoke("contacts","list").first["id"]
    assert_equal "old",invoke("contacts","list").first["id"]
    db=SQLite3::Database.new(File.join(@dir,"suite.sqlite3"))
    assert_equal 2,db.get_first_value("PRAGMA user_version")
    assert_equal 1,db.get_first_value("SELECT count(*) FROM records")
    db.close
  end
  def test_projects
    row=invoke("projects","add","Lab","active")
    assert_equal [row],invoke("projects","search","Lab")
    invoke("projects","add","Bad","unknown",expected:2)
  end
  def test_readinglist
    row=invoke("readinglist","add","Ruby","Author")
    assert_equal [row],invoke("readinglist","list")
  end
  def test_habits
    row=invoke("habits","add","Read","2026-12-15")
    assert_equal [row],invoke("habits","list")
  end
  def test_tickets
    row=invoke("tickets","add","Bug","high")
    invoke("tickets","delete",row["id"])
    assert_empty invoke("tickets","list")
  end
  def test_workflow
    row=invoke("workflow","save","Normalize","trim,upper")
    assert_equal "HELLO",invoke("workflow","run",row["id"]," hello ")["result"]
    invoke("workflow","save","Invalid","shell",expected:2)
    db=SQLite3::Database.new(File.join(@dir,"suite.sqlite3"))
    assert_equal 1,db.get_first_value("SELECT count(*) FROM workflow_runs")
    db.close
  end
  def test_future_version_rejected
    db=SQLite3::Database.new(File.join(@dir,"suite.sqlite3"))
    db.execute("PRAGMA user_version = 99")
    db.close
    invoke("contacts","list",expected:2)
    db=SQLite3::Database.new(File.join(@dir,"suite.sqlite3"))
    assert_equal 99,db.get_first_value("PRAGMA user_version")
    db.close
  end
end
