require_relative "registry"
module CryoPG
  module Software
    module GUI
      GROUPS = {
        "Productivity"=>%w[tasks notes inventory budget contacts bookmarks journal timetracker reminders projects readinglist habits tickets],
        "Developer"=>%w[jsonfmt yamlcheck base64 uuid diff urlcodec regex snippets hex slug mdtoc htmlcodec semver jsonquery jsonmerge],
        "System"=>%w[integrity checksum password diskusage duplicates sysinfo envcheck subnet],
        "Data"=>%w[csv logs textstats unitcalc wordfreq linefilter timestamp datecalc color statistics csvtext],
        "Automation"=>%w[pipeline workflow plugin]
      }.freeze
      LABELS = {"ID"=>"Record ID","DATE"=>"Date (YYYY-MM-DD)","MONTH"=>"Month (YYYY-MM)","DIR"=>"Directory path","FILE"=>"File path","PATH"=>"File path","JSON"=>"JSON document","POINTER"=>"JSON pointer (e.g. /a/0)","MANIFEST"=>"Manifest (JSON text for plugin; path for integrity)","STEPS"=>"Comma-separated transformations","NUMBERS"=>"Comma-separated numbers","TEXT"=>"Text content","CIDR"=>"IP network / prefix","ISO8601"=>"ISO 8601 with timezone","SECONDS"=>"Unix seconds","HEX"=>"Hexadecimal input","VERSION_A"=>"First version","VERSION_B"=>"Second version"}
      def self.module_for(id)
        info = Registry::TOOLS.fetch(id)
        actions = info.fetch("usage").split(" | ").to_h do |line|
          name,*args = line.split(" ")
          fields = args.map do |arg|
            optional = arg.start_with?("[")
            key = arg.delete("[]")
            {"key"=>key,"label"=>LABELS.fetch(key,key.tr("_"," ").capitalize),"required"=>!optional,"multiline"=>%w[TEXT BODY CODE OLD NEW JSON LEFT RIGHT MANIFEST].include?(key)}
          end
          [name,fields]
        end
        {"id"=>id,"title"=>info.fetch("en"),"de"=>info.fetch("de"),"group"=>GROUPS.find { |_,ids| ids.include?(id) }&.first || "Other","actions"=>actions,"web"=>Registry.web?(id)}
      end
      def self.modules
        Registry::TOOLS.keys.map { |id| module_for(id) }
      end
    end
  end
end
