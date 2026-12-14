require "active_record"
ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
ActiveRecord::Schema.define do
  create_table :tasks do |t|
    t.string :name, null: false
    t.boolean :done, default: false, null: false
  end
end
class Task < ActiveRecord::Base
  validates :name, presence: true
end
Task.create!(name: "Ruby Lab")
abort "unexpected result" unless Task.where(done: false).count == 1
puts Task.first.name
