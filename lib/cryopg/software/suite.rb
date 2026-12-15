require_relative "registry"
require_relative "toolbox"
require_relative "sqlite_tools"
require_relative "v3_tools"
module CryoPG
  module Software
    module Suite
      def self.run(tool, action, args, dir)
        raise ArgumentError, "unknown tool/action or wrong argument count" unless Registry.valid?(tool, action, args.size)
        if SQLiteTools::KINDS.include?(tool)
          db = nil
          begin
            db = SQLiteTools.new(dir)
            db.run(tool, action, args)
          rescue LoadError
            raise ArgumentError, "SQLite requires the sqlite3 gem (bundle install)"
          rescue SQLite3::Exception => e
            raise IOError, e.message
          ensure
            db&.close
          end
        elsif V3Tools::IDS.include?(tool)
          V3Tools.run(tool, action, args)
        else
          Toolbox.run(tool, action, args)
        end
      end
    end
  end
end
