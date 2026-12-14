require "minitest/autorun"
require_relative "../lib/cryopg/advanced"
require_relative "../lib/cryopg/jobs"
require_relative "../lib/cryopg/llm"
using CryoPG::Advanced::StringRefinement
class AdvancedTest < Minitest::Test
  def test_language_features
    assert_equal [1, 4, 9], CryoPG::Advanced.lazy_squares(3)
    assert_equal "ruby-lab", " Ruby Lab! ".cryo_slug
    assert_equal "excellent: Ruby", CryoPG::Advanced.label(CryoPG::Advanced::Record.new(name: "Ruby", score: 95))
    assert_equal "ruby", CryoPG::Advanced::Settings.new.theme
    assert_equal [2, 4, 6], CryoPG::Advanced.parallel_map([1, 2, 3]) { |n| n * 2 }
  end
  def test_retry_and_idempotency
    count = 0
    runner = CryoPG::Jobs::Runner.new(sleeper: ->(_) {})
    assert_equal 7, runner.run("a") { count += 1; raise IOError if count == 1; 7 }
    assert_equal 7, runner.run("a") { flunk "duplicate work" }
    assert_equal 2, count
    schedule = CryoPG::Jobs::Schedule.new
    schedule.add(at: 10, key: "b") { 9 }
    assert_empty schedule.due(now: 9, runner: runner)
    assert_equal [9], schedule.due(now: 10, runner: runner)
  end
  def test_llm_transport_without_network
    provider = CryoPG::LLM::OpenAIProvider.new(api_key: "test", model: "test-model", transport: ->(payload) {
      assert_equal 500, payload[:max_completion_tokens]
      {"choices" => [{"message" => {"content" => '{"steps":["test"]}'}}]}
    })
    assert_equal ["test"], provider.call("goal")
  end
  def test_invalid_provider
    provider = CryoPG::LLM::OpenAIProvider.new(api_key: "test", model: "test", transport: ->(_) {
      {"choices" => [{"message" => {"content" => '{"steps":[123]}'}}]}
    })
    assert_raises(TypeError) { provider.call("goal") }
  end
end
