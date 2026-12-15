require "rbconfig"
require_relative "../../lib/cryopg/software/registry"
base = File.expand_path(__dir__)
wish = ENV.fetch("CRYO_WISH", "wish")
commands = CryoPG::Software::Registry::TOOLS.flat_map { |id, meta| meta.fetch("actions").keys.map { |action| "#{id}:#{action}" } }
abort "Unknown desktop argument" unless ARGV.empty? || ARGV == ["--smoke"]
exec(wish, File.join(base, "studio.tcl"), RbConfig.ruby, File.join(base, "bridge.rb"), ARGV.empty? ? "interactive" : "smoke", *commands)
