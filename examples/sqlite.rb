require "sqlite3"
db = SQLite3::Database.new(":memory:")
db.execute("CREATE TABLE tasks (name TEXT NOT NULL)")
db.execute("INSERT INTO tasks (name) VALUES (?)", ["Ruby Lab"])
p db.execute("SELECT name FROM tasks")
db.close
