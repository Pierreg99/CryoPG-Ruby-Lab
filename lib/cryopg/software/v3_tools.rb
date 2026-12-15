require "json"
require "csv"
require "cgi"
require "date"
require "time"
require "rubygems/version"
require_relative "toolbox"
require_relative "plugin_sdk"
require_relative "../core"
module CryoPG
  module Software
    module V3Tools
      IDS = %w[hex slug wordfreq linefilter mdtoc htmlcodec timestamp datecalc color statistics semver jsonquery jsonmerge csvtext plugin].freeze
      def self.slug(text)
        text.downcase.gsub(/[^\p{Alnum}]+/u, "-").gsub(/\A-+|-+\z/, "")
      end
      def self.run(tool, action, args)
        args.each { |arg| Toolbox.bounded(arg) }
        a,b,c = args
        case [tool, action]
        when ["hex","encode"] then {"hex"=>a.unpack1("H*")}
        when ["hex","decode"]
          raise ArgumentError, "invalid hex" unless a.match?(/\A(?:[0-9a-fA-F]{2})*\z/)
          {"text"=>Toolbox.bounded([a].pack("H*").force_encoding("UTF-8"))}
        when ["slug","make"] then {"slug"=>slug(a)}
        when ["wordfreq","count"]
          counts = a.downcase.scan(/[\p{Alnum}]+/u).tally
          {"words"=>counts.sort_by { |word,n| [-n,word] }.first(100).to_h}
        when ["linefilter","match"] then {"lines"=>b.lines(chomp:true).select { |line| line.include?(a) }}
        when ["mdtoc","extract"]
          fenced = false
          rows = a.lines.filter_map do |line|
            if line.match?(/\A\s*`{3,}/)
              fenced = !fenced
              next
            end
            m = line.match(/\A([#]{1,6})\s+(.+?)\s*$/)
            {"level"=>m[1].size,"title"=>m[2],"slug"=>slug(m[2])} if m && !fenced
          end
          {"headings"=>rows}
        when ["htmlcodec","escape"] then {"text"=>CGI.escapeHTML(a)}
        when ["htmlcodec","unescape"] then {"text"=>CGI.unescapeHTML(a)}
        when ["timestamp","fromunix"] then {"utc"=>Time.at(Integer(a,10)).utc.iso8601}
        when ["timestamp","tounix"]
          raise ArgumentError, "explicit timezone required" unless a.match?(/(?:Z|[+-]\d\d:\d\d)\z/)
          {"seconds"=>Time.iso8601(a).to_i}
        when ["datecalc","days"] then {"days"=>(Date.iso8601(b)-Date.iso8601(a)).to_i}
        when ["datecalc","add"] then {"date"=>(Date.iso8601(a)+Toolbox.count(b,-365000,365000)).iso8601}
        when ["color","rgb"]
          raise ArgumentError, "expected six hex digits" unless a.match?(/\A#?[a-fA-F0-9]{6}\z/)
          {"rgb"=>a.delete_prefix("#").scan(/../).map { |x| x.to_i(16) }}
        when ["color","hex"] then {"hex"=>"#%02X%02X%02X" % args.map { |v| Toolbox.count(v,0,255) }}
        when ["statistics","summary"]
          values = a.split(",").map { |v| Float(v) }
          raise ArgumentError, "finite numbers required" unless values.size.between?(1,10000) && values.all?(&:finite?)
          result = Core.summarize(values).merge(min:values.min,max:values.max)
          raise ArgumentError, "numeric overflow" unless result.values.all? { |v| !v.is_a?(Float) || v.finite? }
          result
        when ["semver","compare"]
          # RubyGems ordering for numeric release triplets; no prerelease/build metadata.
          raise ArgumentError, "expected numeric major.minor.patch" unless args.all? { |v| v.match?(/\A(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z/) }
          {"comparison"=>Gem::Version.new(a) <=> Gem::Version.new(b)}
        when ["jsonquery","get"]
          value = JSON.parse(a,max_nesting:50)
          raise ArgumentError, "JSON pointer must begin with /" unless b.empty? || b.start_with?("/")
          unless b.empty?
            b.split("/",-1).drop(1).each do |part|
              raise ArgumentError, "invalid pointer escape" if part.match?(/~(?![01])/)
              key = part.gsub("~1","/").gsub("~0","~")
              if value.is_a?(Array)
                raise ArgumentError, "invalid array index" unless key.match?(/\A(?:0|[1-9]\d*)\z/)
                value = value.fetch(Integer(key,10))
              elsif value.is_a?(Hash)
                value = value.fetch(key)
              else
                raise ArgumentError, "pointer not found"
              end
            end
          end
          {"value"=>value}
        when ["jsonmerge","merge"]
          left,right = [a,b].map { |s| JSON.parse(s,max_nesting:50) }
          raise ArgumentError, "objects required" unless left.is_a?(Hash) && right.is_a?(Hash)
          {"merged"=>left.merge(right)}
        when ["csvtext","convert"]
          rows = CSV.parse(a,headers:true)
          raise ArgumentError, "unique nonempty headers required" unless rows.headers && rows.headers.all? { |h| h && !h.empty? } && rows.headers.uniq == rows.headers
          {"rows"=>rows.map(&:to_h)}
        when ["plugin","validate"] then PluginSDK.validate(a)
        when ["plugin","run"] then PluginSDK.execute(PluginSDK.validate(a).fetch("steps"),b)
        else raise ArgumentError, "unknown V3 command"
        end
      rescue IndexError, RangeError, EncodingError => e
        raise ArgumentError,e.message
      end
    end
  end
end
