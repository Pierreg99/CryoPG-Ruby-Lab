require "json"
require_relative "../../lib/cryopg"
require_relative "../../lib/cryopg/llm"
live = ARGV.delete("--live")
provider = nil
if live
  abort "Set CRYO_ALLOW_PAID_API=1 to allow one network request" unless ENV["CRYO_ALLOW_PAID_API"] == "1"
  provider = CryoPG::LLM::OpenAIProvider.new(api_key: ENV.fetch("OPENAI_API_KEY"), model: ENV.fetch("OPENAI_MODEL"))
end
puts JSON.pretty_generate(CryoPG::Agents::Planner.new(provider: provider).plan(ARGV.empty? ? "Build a Ruby application" : ARGV.join(" ")))
