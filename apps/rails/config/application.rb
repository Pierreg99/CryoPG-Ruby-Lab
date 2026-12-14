require "logger"
require "securerandom"
require "rails"
require "action_controller/railtie"
require "action_cable/engine"
require_relative "../../../lib/cryopg"
module RubyLab
  class Application < Rails::Application
    config.root = File.expand_path("..", __dir__)
    config.load_defaults 8.0
    config.eager_load = false
    config.secret_key_base = ENV.fetch("SECRET_KEY_BASE") do
      raise "SECRET_KEY_BASE required in production" if Rails.env.production?
      SecureRandom.hex(64)
    end
    config.hosts = ["localhost", "127.0.0.1"]
    config.action_cable.mount_path = nil
    config.action_cable.allowed_request_origins = ["http://localhost:3000", "http://127.0.0.1:3000"]
    config.action_cable.cable = {"adapter" => "async"}
  end
end
