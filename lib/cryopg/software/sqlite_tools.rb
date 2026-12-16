require "json"
require "date"
require "uri"
require "fileutils"
require "securerandom"
require "time"
require_relative "catalog"
require_relative "migrations"
require_relative "plugin_sdk"

module CryoPG
  module Software
    class SQLiteTools
      KINDS = %w[contacts bookmarks snippets journal timetracker reminders projects readinglist habits tickets workflow].freeze
      def initialize(dir)
        require "sqlite3"
        FileUtils.mkdir_p(dir, mode: 0700)
        path = File.join(dir, "suite.sqlite3")
        File.open(path, File::WRONLY | File::CREAT, 0600) {}
        @db = SQLite3::Database.new(path)
        @db.busy_timeout = 5000
        Migrations.apply(@db)
      rescue StandardError
        @db&.close
        raise
      end
      def close = @db.close
      def rows(kind)
        @db.execute("SELECT id, payload FROM records WHERE kind = ? ORDER BY created_at, id", [kind]).map { |id, payload| JSON.parse(payload).merge("id" => id) }
      end
      def add(kind, a, b)
        a = Catalog.text(a, "first field")
        payload = case kind
        when "contacts"
          email = Catalog.text(b, "email")
          raise ArgumentError, "invalid email" unless email.match?(/\A[^\s@]+@[^\s@]+\.[^\s@]+\z/)
          {"name"=>a, "email"=>email}
        when "bookmarks"
          url = URI.parse(Catalog.text(b, "URL", 2048))
          raise ArgumentError, "HTTP(S) URL without credentials required" unless url.is_a?(URI::HTTP) && url.host && !url.userinfo
          {"title"=>a, "url"=>url.to_s}
        when "snippets" then {"title"=>a, "code"=>Catalog.text(b, "code", 20_000)}
        when "journal" then {"date"=>Date.iso8601(a).iso8601, "text"=>Catalog.text(b, "text", 20_000)}
        when "timetracker"
          minutes = Integer(b, 10)
          raise ArgumentError, "minutes must be 1..1440" unless minutes.between?(1, 1440)
          {"project"=>a, "minutes"=>minutes}
        when "reminders" then {"title"=>a, "date"=>Date.iso8601(b).iso8601, "done"=>false}
        when "projects"
          raise ArgumentError, "status: planned, active or done" unless %w[planned active done].include?(b)
          {"name"=>a,"status"=>b}
        when "readinglist" then {"title"=>a,"author"=>Catalog.text(b,"author")}
        when "habits" then {"name"=>a,"date"=>Date.iso8601(b).iso8601}
        when "tickets"
          raise ArgumentError, "priority: low, normal or high" unless %w[low normal high].include?(b)
          {"title"=>a,"priority"=>b}
        when "workflow"
          {"name"=>a,"steps"=>PluginSDK.steps(b.split(","))}
        end
        id = SecureRandom.uuid
        @db.execute("INSERT INTO records(kind,id,payload,created_at) VALUES(?,?,?,?)", [kind, id, JSON.generate(payload), Time.now.utc.iso8601(6)])
        payload.merge("id"=>id)
      rescue URI::InvalidURIError => e
        raise ArgumentError, e.message
      end
      def run(kind, action, args)
        raise ArgumentError, "unknown kind" unless KINDS.include?(kind)
        a, b = args
        case action
        when "add", "save" then add(kind, a, b)
        when "run"
          row = rows(kind).find { |r| r["id"] == a }
          raise ArgumentError, "unknown workflow ID" unless row
          result = PluginSDK.execute(row.fetch("steps"), b)
          @db.execute("INSERT INTO workflow_runs(id,workflow_id,status,created_at) VALUES(?,?,?,?)", [SecureRandom.uuid,a,"ok",Time.now.utc.iso8601(6)])
          result.merge("workflow_id"=>a)
        when "list" then rows(kind)
        when "search"
          term = Catalog.text(a, "query").downcase
          rows(kind).select { |r| r.reject { |k, _| k == "id" }.values.any? { |v| v.to_s.downcase.include?(term) } }
        when "delete"
          @db.execute("DELETE FROM records WHERE kind = ? AND id = ?", [kind, a])
          raise ArgumentError, "unknown record ID" if @db.changes.zero?
          {"deleted"=>a}
        when "summary"
          result = rows(kind).group_by { |r| r.fetch("project") }.transform_values { |r| r.sum { |v| v.fetch("minutes") } }
          {"minutes_by_project"=>result, "total_minutes"=>result.values.sum}
        when "due"
          date = Date.iso8601(a).iso8601
          rows(kind).select { |r| !r.fetch("done") && r.fetch("date") <= date }
        when "done"
          row = nil
          @db.transaction do
            row = rows(kind).find { |r| r["id"] == a }
            raise ArgumentError, "unknown record ID" unless row
            row["done"] = true
            @db.execute("UPDATE records SET payload = ? WHERE kind = ? AND id = ?", [JSON.generate(row.reject { |k, _| k == "id" }), kind, a])
          end
          row
        else raise ArgumentError, "unknown database action"
        end
      end
    end
  end
end
