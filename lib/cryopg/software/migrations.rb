module CryoPG
  module Software
    module Migrations
      CURRENT = 2
      def self.apply(db)
        db.execute("BEGIN IMMEDIATE")
        begin
          version = db.get_first_value("PRAGMA user_version").to_i
          raise ArgumentError, "database schema is newer than supported" if version > CURRENT
          if version < 1
            db.execute("CREATE TABLE IF NOT EXISTS records (kind TEXT NOT NULL, id TEXT PRIMARY KEY, payload TEXT NOT NULL, created_at TEXT NOT NULL)")
            db.execute("CREATE INDEX IF NOT EXISTS records_kind ON records(kind, created_at)")
            db.execute("PRAGMA user_version = 1")
          end
          if version < 2
            db.execute("CREATE TABLE IF NOT EXISTS workflow_runs (id TEXT PRIMARY KEY, workflow_id TEXT NOT NULL, status TEXT NOT NULL, created_at TEXT NOT NULL)")
            db.execute("CREATE INDEX IF NOT EXISTS runs_workflow ON workflow_runs(workflow_id)")
            db.execute("PRAGMA user_version = 2")
          end
          db.execute("COMMIT")
        rescue StandardError
          db.execute("ROLLBACK") if db.transaction_active?
          raise
        end
      end
    end
  end
end
