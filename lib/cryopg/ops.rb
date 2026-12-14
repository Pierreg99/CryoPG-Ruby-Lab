module CryoPG
  module Ops
    def self.config(env = ENV)
      port = Integer(env.fetch("PORT", "3000"), 10)
      raise ArgumentError, "invalid port" unless port.between?(1, 65_535)
      { port: port, environment: env.fetch("RACK_ENV", "development") }
    end
  end
end
