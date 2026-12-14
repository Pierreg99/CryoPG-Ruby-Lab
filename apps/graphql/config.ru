require "json"
require_relative "schema"
run lambda { |env|
  unless env["REQUEST_METHOD"] == "POST" && env["PATH_INFO"] == "/graphql"
    next [404, {"content-type"=>"application/json"}, ['{"error":"not_found"}']]
  end
  begin
    raw = env.fetch("rack.input").read(8193)
    raise ArgumentError if raw.bytesize > 8192
    body = JSON.parse(raw)
    query = body.fetch("query")
    raise ArgumentError unless query.is_a?(String)
    result = RubyLabGraphQL::Schema.execute(query).to_h
    [200, {"content-type"=>"application/json"}, [JSON.generate(result)]]
  rescue JSON::ParserError, KeyError, ArgumentError, TypeError
    [400, {"content-type"=>"application/json"}, ['{"error":"invalid_request"}']]
  end
}
