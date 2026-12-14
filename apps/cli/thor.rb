require "thor"
require "json"
require_relative "../../lib/cryopg"
class RubyLabCLI < Thor
  def self.exit_on_failure? = true
  desc "health", "Show service health"
  def health
    puts JSON.generate(CryoPG::API.health)
  end
end
RubyLabCLI.start(ARGV) if $PROGRAM_NAME == __FILE__
