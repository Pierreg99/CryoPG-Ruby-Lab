require "json"
require "yaml"
require "base64"
require "digest"
require "securerandom"
require "uri"
require "find"
require "rbconfig"
require "date"

module CryoPG
  module Software
    module Toolbox
      def self.bounded(text, max = 65_536)
        raise ArgumentError, "input exceeds #{max} bytes" unless text.is_a?(String) && text.bytesize <= max && text.valid_encoding?
        text
      end
      def self.count(value, min, max)
        n = Integer(value, 10)
        raise ArgumentError, "expected #{min}..#{max}" unless n.between?(min, max)
        n
      end
      def self.files(dir)
        root = File.realpath(dir)
        raise ArgumentError, "directory required" unless File.directory?(root)
        rows = []
        Find.find(root) do |path|
          if File.symlink?(path)
            Find.prune
          elsif File.file?(path)
            rows << [path, File.size(path)]
            raise ArgumentError, "directory exceeds 10000 files" if rows.size > 10_000
          end
        end
        rows
      end
      def self.run(tool, action, args)
        a, b, c = args
        args.each { |v| bounded(v) }
        case [tool, action]
        when ["jsonfmt", "format"] then {"formatted" => JSON.pretty_generate(JSON.parse(a, max_nesting: 50))}
        when ["yamlcheck", "validate"]
          {"valid" => true, "data" => YAML.safe_load(a, permitted_classes: [], permitted_symbols: [], aliases: false)}
        when ["base64", "encode"] then {"encoded" => Base64.strict_encode64(a)}
        when ["base64", "decode"]
          decoded = Base64.strict_decode64(a).force_encoding(Encoding::UTF_8)
          {"decoded" => bounded(decoded)}
        when ["checksum", "file"]
          raise ArgumentError, "regular file required" unless File.file?(a)
          {"sha256" => Digest::SHA256.file(a).hexdigest}
        when ["uuid", "generate"] then {"uuids" => Array.new(count(a, 1, 100)) { SecureRandom.uuid }}
        when ["textstats", "count"] then {"characters" => a.length, "bytes" => a.bytesize, "words" => a.split.size, "lines" => a.lines.size}
        when ["diff", "compare"]
          old, new_lines = a.lines(chomp: true), b.lines(chomp: true)
          raise ArgumentError, "at most 1000 lines per input" if [old.size, new_lines.size].max > 1000
          {"changes" => (0...[old.size, new_lines.size].max).filter_map { |i| {"line" => i + 1, "old" => old[i], "new" => new_lines[i]} if old[i] != new_lines[i] }}
        when ["urlcodec", "encode"] then {"encoded" => URI.encode_www_form_component(a)}
        when ["urlcodec", "decode"] then {"decoded" => bounded(URI.decode_www_form_component(a))}
        when ["regex", "match"]
          pattern = Regexp.new(bounded(a, 500), timeout: 0.1)
          match = pattern.match(bounded(b, 8192))
          {"matched" => !match.nil?, "captures" => match&.captures || [], "match" => match&.to_s}
        when ["password", "generate"]
          alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*".chars
          {"password" => Array.new(count(a, 12, 128)) { alphabet[SecureRandom.random_number(alphabet.size)] }.join}
        when ["diskusage", "report"]
          rows = files(a)
          {"files" => rows.size, "bytes" => rows.sum(&:last), "largest" => rows.sort_by { |p, size| [-size, p] }.first(10).map { |p, size| {"path" => p, "bytes" => size} }}
        when ["duplicates", "report"]
          groups = files(a).group_by(&:last).values.select { |g| g.size > 1 }
          matches = groups.flat_map { |g| g.group_by { |p, _| Digest::SHA256.file(p).hexdigest }.select { |_, v| v.size > 1 }.map { |hash, v| {"sha256" => hash, "bytes_each" => v.first.last, "paths" => v.map(&:first).sort} } }
          {"groups" => matches}
        when ["sysinfo", "report"] then {"ruby" => RUBY_VERSION, "platform" => RUBY_PLATFORM, "host_os" => RbConfig::CONFIG.fetch("host_os")}
        when ["envcheck", "check"]
          raise ArgumentError, "invalid environment name" unless a.match?(/\A[A-Za-z_][A-Za-z0-9_]{0,127}\z/)
          {"name" => a, "present" => ENV.key?(a)}
        when ["pipeline", "run"]
          steps = a.split(",")
          raise ArgumentError, "1 to 8 steps required" unless steps.size.between?(1, 8)
          value = steps.reduce(b) do |v, step|
            case step
            when "trim" then v.strip
            when "upper" then v.upcase
            when "lower" then v.downcase
            when "reverse" then v.reverse
            when "sort-lines" then v.lines(chomp: true).sort.join("\n")
            when "unique-lines" then v.lines(chomp: true).uniq.join("\n")
            else raise ArgumentError, "unsupported pipeline step"
            end
          end
          {"result" => value, "steps" => steps}
        when ["unitcalc", "convert"]
          n = Float(a)
          raise ArgumentError, "finite value required" unless n.finite?
          length = {"mm"=>0.001, "cm"=>0.01, "m"=>1.0, "km"=>1000.0, "in"=>0.0254, "ft"=>0.3048, "mi"=>1609.344}
          temperature = %w[C F K]
          result = if length.key?(b) && length.key?(c)
            n * length.fetch(b) / length.fetch(c)
          elsif temperature.include?(b) && temperature.include?(c)
            kelvin = b == "C" ? n + 273.15 : b == "F" ? (n - 32) * 5.0 / 9 + 273.15 : n
            raise ArgumentError, "below absolute zero" if kelvin < -1e-9
            c == "C" ? kelvin - 273.15 : c == "F" ? (kelvin - 273.15) * 9.0 / 5 + 32 : kelvin
          else
            raise ArgumentError, "incompatible or unknown units"
          end
          raise ArgumentError, "result outside numeric range" unless result.finite?
          {"value" => result, "unit" => c}
        else raise ArgumentError, "unknown toolbox command"
        end
      rescue Psych::Exception, RegexpError, Regexp::TimeoutError, EncodingError => e
        raise ArgumentError, e.message
      end
    end
  end
end
