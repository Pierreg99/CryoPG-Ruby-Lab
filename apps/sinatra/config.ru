require "sinatra/base"
require "json"
require_relative "../../lib/cryopg"
class RubyLabWeb < Sinatra::Base
  get "/health" do
    content_type :json
    JSON.generate(CryoPG::API.health)
  end
  get "/hello" do
    CryoPG::Web.greeting(params.fetch("name", "Ruby"))
  end
end
run RubyLabWeb
