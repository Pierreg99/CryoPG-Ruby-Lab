require "rbconfig"
require_relative "../../lib/cryopg/software/gui"
base = File.expand_path(__dir__)
wish = ENV.fetch("CRYO_WISH", "wish")
mode = ARGV == ["--smoke"] ? "smoke" : "interactive"
selected = ARGV.first == "--tool" && ARGV.size == 2 ? ARGV.last : nil
abort "Unknown desktop argument" unless ARGV.empty? || mode == "smoke" || (selected && CryoPG::Software::Registry::TOOLS.key?(selected))
modules = CryoPG::Software::GUI.modules
modules = modules.select { |m| m["id"] == selected } if selected
commands = modules.flat_map do |m|
  m.fetch("actions").map { |action,fields| [m.fetch("id") + ":" + action,m.fetch("title"),*fields.map { |field| field.fetch("label") + (field.fetch("required") ? "" : " (optional)") }].join("|") }
end
exec(wish, File.join(base,"studio.tcl"),RbConfig.ruby,File.join(base,"bridge.rb"),mode,*commands)
