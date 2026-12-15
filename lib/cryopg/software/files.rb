require "digest"
require "find"
require "json"
require "csv"
require "ipaddr"

module CryoPG
  module Software
    module Files
      def self.manifest(root)
        root = File.realpath(root)
        raise ArgumentError, "directory required" unless File.directory?(root)
        entries = {}
        Find.find(root) do |path|
          if File.symlink?(path)
            Find.prune
          elsif File.file?(path)
            name = path.delete_prefix(root.end_with?(File::SEPARATOR) ? root : root + File::SEPARATOR)
            entries[name] = { "bytes" => File.size(path), "sha256" => Digest::SHA256.file(path).hexdigest }
          end
        end
        entries.sort.to_h
      end

      def self.verify(root, expected)
        raise ArgumentError, "invalid manifest" unless expected.is_a?(Hash) && expected.values.all? { |v| v.is_a?(Hash) && v["sha256"].is_a?(String) && v["bytes"].is_a?(Integer) }
        actual = manifest(root)
        missing = expected.keys - actual.keys
        added = actual.keys - expected.keys
        changed = (expected.keys & actual.keys).select { |k| expected[k] != actual[k] }
        { "ok" => missing.empty? && added.empty? && changed.empty?, "missing" => missing.sort, "added" => added.sort, "changed" => changed.sort }
      end

      def self.csv_report(path, column)
        count = 0
        total = 0
        CSV.open(path, headers: true) do |csv|
          first = csv.shift
          raise ArgumentError, "missing column: #{column}" unless csv.headers.is_a?(Array) && csv.headers.include?(column)
          consume = lambda do |row|
            count += 1
            total += Catalog.money(row.fetch(column))
          end
          consume.call(first) if first
          csv.each(&consume)
        end
        { "rows" => count, "sum_cents" => total }
      end

      def self.log_report(path)
        levels = Hash.new(0)
        lines = 0
        File.foreach(path, encoding: "UTF-8") do |line|
          lines += 1
          level = line[/\b(DEBUG|INFO|WARN|ERROR|FATAL)\b/, 1] || "OTHER"
          levels[level] += 1
        end
        { "lines" => lines, "levels" => levels.sort.to_h }
      end

      def self.subnet(cidr)
        raise ArgumentError, "CIDR prefix required" unless cidr.include?("/")
        network = IPAddr.new(cidr)
        bits = network.ipv4? ? 32 : 128
        prefix = network.prefix
        range = network.to_range
        { "network" => range.first.to_s, "last" => range.last.to_s, "prefix" => prefix, "addresses" => (1 << (bits - prefix)), "family" => network.ipv4? ? "IPv4" : "IPv6" }
      end
    end
  end
end
