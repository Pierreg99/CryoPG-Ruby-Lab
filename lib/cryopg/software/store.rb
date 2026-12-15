require "json"
require "fileutils"
require "tempfile"
require "securerandom"

module CryoPG
  module Software
    class Store
      def initialize(path)
        @path = File.expand_path(path)
      end

      def read
        transaction(write: false) { |rows| rows }
      end

      def transaction(write: true)
        FileUtils.mkdir_p(File.dirname(@path))
        File.open(@path + ".lock", File::RDWR | File::CREAT, 0600) do |lock|
          lock.flock(File::LOCK_EX)
          rows = File.exist?(@path) ? JSON.parse(File.read(@path)) : []
          raise ArgumentError, "invalid database format" unless rows.is_a?(Array) && rows.all? { |r| r.is_a?(Hash) }
          result = yield(rows)
          if write
            Tempfile.create([".cryo-", ".json"], File.dirname(@path)) do |tmp|
              tmp.write(JSON.pretty_generate(rows))
              tmp.flush
              tmp.fsync
              tmp.close
              File.rename(tmp.path, @path)
            end
          end
          result
        end
      end

      def add(fields)
        transaction do |rows|
          record = fields.merge("id" => SecureRandom.uuid)
          rows << record
          record
        end
      end

      def change(id)
        transaction do |rows|
          record = rows.find { |r| r.fetch("id") == id }
          raise ArgumentError, "unknown record ID" unless record
          yield(record)
          record
        end
      end

      def delete(id)
        transaction do |rows|
          index = rows.index { |r| r.fetch("id") == id }
          raise ArgumentError, "unknown record ID" unless index
          rows.delete_at(index)
        end
      end
    end
  end
end
