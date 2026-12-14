require "graphql"
require_relative "../../lib/cryopg"
module RubyLabGraphQL
  class Query < GraphQL::Schema::Object
    field :health, String, null: false
    field :version, String, null: false
    def health
      CryoPG::API.health.fetch(:status)
    end
    def version
      CryoPG::VERSION
    end
  end
  class Schema < GraphQL::Schema
    query Query
    max_depth 5
    max_complexity 30
  end
end
