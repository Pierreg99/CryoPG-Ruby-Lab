require "logger"
require "rails"
require "action_controller/railtie"
require_relative "../../lib/cryopg"
class RubyLabApplication < Rails::Application
  config.load_defaults 8.0
  config.eager_load = false
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE") do
    raise "SECRET_KEY_BASE required in production" if Rails.env.production?
    "local-development-only-" * 4
  end
  config.hosts = ["localhost", "127.0.0.1"]
end
class HealthController < ActionController::API
  def show
    render json: CryoPG::API.health
  end
end
RubyLabApplication.initialize!
RubyLabApplication.routes.draw do
  get "/health", to: "health#show"
end
run RubyLabApplication
