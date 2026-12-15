require "minitest/autorun"
require "tmpdir"
require "stringio"
require "open3"
require "rbconfig"
require_relative "../lib/cryopg/software/cli"
require_relative "../lib/cryopg"

class SoftwareTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
  end
  def teardown
    FileUtils.remove_entry(@dir)
  end
  def invoke(*args, expected: 0)
    out, err = StringIO.new, StringIO.new
    status = CryoPG::Software::CLI.run(["--data-dir", @dir, *args], out: out, err: err)
    assert_equal expected, status, err.string
    expected == 2 ? err.string : JSON.parse(out.string)
  end
  def test_tasks_persist_and_complete
    task = invoke("tasks", "add", "Ship lab", "2026-12-30")
    assert_equal false, task["done"]
    assert_equal [task], invoke("tasks", "list")
    assert_equal true, invoke("tasks", "done", task["id"])["done"]
    invoke("tasks", "delete", task["id"])
    assert_empty invoke("tasks", "list")
    invoke("tasks", "done", task["id"], expected: 2)
  end
  def test_invalid_date
    invoke("tasks", "add", "Bad date", "2026-02-31", expected: 2)
    assert_empty invoke("tasks", "list")
  end
  def test_notes_search
    note = invoke("notes", "add", "Ruby", "Persistent storage")
    assert_equal [note], invoke("notes", "search", "STORAGE")
    assert_empty invoke("notes", "search", "missing")
  end
  def test_inventory
    item = invoke("inventory", "add", "Cable", "4", "2.50")
    assert_equal 1000, invoke("inventory", "total")["value_cents"]
    invoke("inventory", "adjust", item["id"], "-5", expected: 2)
    assert_equal 4, invoke("inventory", "list").first["quantity"]
    invoke("inventory", "adjust", item["id"], "-1")
    assert_equal 750, invoke("inventory", "total")["value_cents"]
  end
  def test_budget_exact_cents
    invoke("budget", "add", "salary", "20.00", "2026-12-01")
    invoke("budget", "add", "food", "-2.35", "2026-12-02")
    invoke("budget", "add", "food", "-0.10", "2026-12-03")
    report = invoke("budget", "report", "2026-12")
    assert_equal 1755, report["balance_cents"]
    assert_equal 245, report["expense_cents"]
    invoke("budget", "add", "food", "0.001", "2026-12-03", expected: 2)
  end
  def test_integrity
    folder = File.join(@dir, "files")
    Dir.mkdir(folder)
    path = File.join(folder, "file.txt")
    File.write(path, "before")
    manifest = invoke("integrity", "create", folder)
    saved = File.join(@dir, "manifest.json")
    File.write(saved, JSON.generate(manifest))
    assert invoke("integrity", "verify", folder, saved)["ok"]
    File.write(path, "after")
    assert_equal ["file.txt"], invoke("integrity", "verify", folder, saved, expected: 3)["changed"]
  end
  def test_csv_report
    path = File.join(@dir, "input.csv")
    File.write(path, "name,amount\na,1.10\nb,-0.25\n")
    assert_equal({"rows"=>2, "sum_cents"=>85}, invoke("csv", "report", path, "amount"))
    invoke("csv", "report", path, "missing", expected: 2)
  end
  def test_logs
    path = File.join(@dir, "test.log")
    File.write(path, "INFO boot\nERROR bad\nunknown\n")
    assert_equal({"lines"=>3, "levels"=>{"ERROR"=>1, "INFO"=>1, "OTHER"=>1}}, invoke("logs", "report", path))
  end
  def test_subnet
    report = invoke("subnet", "inspect", "192.0.2.45/24")
    assert_equal "192.0.2.0", report["network"]
    assert_equal 256, report["addresses"]
    assert_equal 4, invoke("subnet", "inspect", "2001:db8::/126")["addresses"]
    invoke("subnet", "inspect", "invalid", expected: 2)
  end
  def test_corrupt_store_preserved
    path = File.join(@dir, "notes.json")
    File.write(path, "broken")
    invoke("notes", "add", "x", "y", expected: 2)
    assert_equal "broken", File.read(path)
  end
  def test_executable_process
    exe = File.expand_path("../exe/cryo-software", __dir__)
    out, err, status = Open3.capture3(RbConfig.ruby, exe, "--data-dir", @dir, "tasks", "list")
    assert status.success?, err
    assert_equal [], JSON.parse(out)
  end
  def test_range_regression
    assert_equal({count: 3, sum: 6, mean: 2.0}, CryoPG::Core.summarize(1..3))
    assert_nil CryoPG::Core.summarize(3..1)[:mean]
  end
end
