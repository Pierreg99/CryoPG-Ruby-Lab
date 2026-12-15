require "json"
require "optparse"
require_relative "catalog"
require_relative "files"
require_relative "suite"

module CryoPG
  module Software
    class CLI
      COMMANDS = {
        "tasks" => { "add" => [1, 2], "list" => [0], "done" => [1], "delete" => [1] },
        "notes" => { "add" => [2], "list" => [0], "search" => [1], "delete" => [1] },
        "inventory" => { "add" => [3], "list" => [0], "adjust" => [2], "total" => [0], "delete" => [1] },
        "budget" => { "add" => [3], "list" => [0], "report" => [1], "delete" => [1] }
      }.freeze
      CLASSES = { "tasks" => Catalog::Tasks, "notes" => Catalog::Notes, "inventory" => Catalog::Inventory, "budget" => Catalog::Budget }.freeze
      HELP = <<~TEXT
        cryo-software [--data-dir DIR] TOOL ACTION [ARGS]
        tasks add TITLE [YYYY-MM-DD] | list | done ID | delete ID
        notes add TITLE BODY | list | search QUERY | delete ID
        inventory add NAME QUANTITY PRICE | list | adjust ID DELTA | total | delete ID
        budget add CATEGORY SIGNED_AMOUNT YYYY-MM-DD | list | report YYYY-MM | delete ID
        integrity create DIR | verify DIR MANIFEST_JSON
        csv report FILE COLUMN
        logs report FILE
        subnet inspect CIDR
        All outputs are JSON (except help/errors). Money is integer cents.
      TEXT

      def self.run(argv, out: $stdout, err: $stderr, env: ENV)
        args = argv.dup
        dir = env.fetch("CRYO_DATA_DIR") { File.join(Dir.home, ".cryo-ruby") }
        parser = OptionParser.new { |p| p.on("--data-dir DIR") { |v| dir = v } }
        parser.order!(args)
        if args.empty? || %w[help --help -h].include?(args.first)
          out.puts HELP
          out.puts "V2/V3 tools:"
          Registry::TOOLS.each { |id, meta| out.puts "  #{id} #{meta.fetch('usage')}" unless Registry::LEGACY.include?(id) }
          return 0
        end
        tool, action, *params = args
        result = if COMMANDS.key?(tool)
          allowed = COMMANDS.fetch(tool)[action]
          raise ArgumentError, "unknown action or wrong argument count" unless allowed&.include?(params.size)
          service = CLASSES.fetch(tool).new(Store.new(File.join(dir, tool + ".json")))
          service.public_send(action, *params)
        else
          if Registry::TOOLS.key?(tool) && !Registry::LEGACY.include?(tool)
            Suite.run(tool, action, params, dir)
          else
          case [tool, action, params.length]
          when ["integrity", "create", 1] then Files.manifest(params[0])
          when ["integrity", "verify", 2] then Files.verify(params[0], JSON.parse(File.read(params[1])))
          when ["csv", "report", 2] then Files.csv_report(*params)
          when ["logs", "report", 1] then Files.log_report(params[0])
          when ["subnet", "inspect", 1] then Files.subnet(params[0])
          else raise ArgumentError, "unknown tool/action or wrong argument count"
          end
          end
        end
        out.puts JSON.pretty_generate(result)
        tool == "integrity" && action == "verify" && !result["ok"] ? 3 : 0
      rescue ArgumentError, KeyError, TypeError, JSON::ParserError, CSV::MalformedCSVError, SystemCallError, IOError, OptParse::ParseError => e
        err.puts "Error: #{e.message}"
        2
      end
    end
  end
end
