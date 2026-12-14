require "rack/test"
require "rack"
require "json"
path = ARGV.fetch(0)
app, = Rack::Builder.parse_file(path)
session = Rack::Test::Session.new(Rack::MockSession.new(app, "localhost"))
session.get("/health")
abort "Health failed: #{session.last_response.status}" unless session.last_response.status == 200
abort "Invalid health payload" unless JSON.parse(session.last_response.body)["status"] == "ok"
puts "PASS #{path}"
