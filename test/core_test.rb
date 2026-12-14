require "minitest/autorun"
require_relative "../lib/cryopg"
class LabTest < Minitest::Test
  def test_core
    assert_equal({count: 3, sum: 6, mean: 2.0}, CryoPG::Core.summarize([1, 2, 3]))
    assert_nil CryoPG::Core.summarize([])[:mean]
    assert_raises(ArgumentError) { CryoPG::Core.summarize(["bad"]) }
  end
  def test_api
    assert_equal 200, CryoPG::API.response("/health").first
    assert_equal 404, CryoPG::API.response("/missing").first
  end
  def test_automation
    results = CryoPG::Automation.run(ok: -> { 1 }, bad: -> { raise "failure" })
    assert_equal [:ok, :failed], results.map { |r| r[:status] }
  end
  def test_agents
    assert_equal "plan-only", CryoPG::Agents::Planner.new.plan("test")[:mode]
    assert_raises(ArgumentError) { CryoPG::Agents::Planner.new.plan("") }
    assert_raises(TypeError) { CryoPG::Agents::Planner.new(provider: ->(_) { nil }).plan("test") }
  end
  def test_data
    assert_equal({"a" => 5}, CryoPG::Data.aggregate("category,amount\na,2\na,3\n"))
    assert_raises(ArgumentError) { CryoPG::Data.aggregate("category,amount\na,invalid\n") }
  end
  def test_security
    sig = CryoPG::Security.signature("secret", "payload")
    assert CryoPG::Security.valid_signature?("secret", "payload", sig)
    refute CryoPG::Security.valid_signature?("secret", "changed", sig)
    refute CryoPG::Security.valid_signature?("secret", "payload", nil)
  end
  def test_performance
    result = CryoPG::Performance.measure(iterations: 3) { 1 + 1 }
    assert_equal 3, result[:iterations]
    assert_operator result[:elapsed_seconds], :>=, 0
  end
  def test_creative
    world = CryoPG::Creative::World.new
    assert_equal [2, -1], world.step(2, -1)
    assert_equal [3, 0], world.step(1, 1)
  end
  def test_bot
    assert_equal "pong", CryoPG::Bot.reply("!ping")
    assert_nil CryoPG::Bot.reply("unknown")
  end
  def test_web
    assert_equal "Hello, &lt;script&gt;!", CryoPG::Web.greeting("<script>")
  end
  def test_ops
    assert_equal 3000, CryoPG::Ops.config({})[:port]
    assert_raises(ArgumentError) { CryoPG::Ops.config({"PORT" => "0"}) }
  end
  def test_contract
    assert CryoPG::Testing.contract?(CryoPG::API.response("/health"))
    refute CryoPG::Testing.contract?([999, {}])
  end
end
