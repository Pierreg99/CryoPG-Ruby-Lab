require "rack"
require "rack/test"
require "json"
require "minitest/autorun"
require_relative "../apps/graphql/schema"
class IntegrationContract < Minitest::Test
  def test_graphql
    result = RubyLabGraphQL::Schema.execute("{ health version }").to_h
    assert_equal "ok", result.fetch("data").fetch("health")
    assert RubyLabGraphQL::Schema.execute("{ unknown }").to_h.key?("errors")
    app, = Rack::Builder.parse_file("apps/graphql/config.ru")
    session = Rack::Test::Session.new(Rack::MockSession.new(app))
    session.post("/graphql", JSON.generate(query: "{ health }"), {"CONTENT_TYPE"=>"application/json"})
    assert_equal 200, session.last_response.status
    assert_equal "ok", JSON.parse(session.last_response.body).dig("data", "health")
    session.post("/graphql", "invalid")
    assert_equal 400, session.last_response.status
    session.post("/graphql", JSON.generate(query: "x" * 9000))
    assert_equal 400, session.last_response.status
  end
  def test_rails_turbo
    app, = Rack::Builder.parse_file("apps/rails/config.ru")
    session = Rack::Test::Session.new(Rack::MockSession.new(app, "localhost"))
    session.get("/turbo")
    assert_equal 200, session.last_response.status
    assert_includes session.last_response.content_type, "text/vnd.turbo-stream.html"
    assert_includes session.last_response.body, 'target="status"'
  end
end
