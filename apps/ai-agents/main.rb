require "json"
require_relative "../../lib/cryopg"
puts JSON.pretty_generate(CryoPG::Agents::Planner.new.plan(ARGV.empty? ? "Build a Ruby application" : ARGV.join(" ")))
