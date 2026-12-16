require "json"
require_relative "toolbox"
module CryoPG
  module Software
    module PluginSDK
      VERSION = 1
      STEPS = %w[trim upper lower reverse sort-lines unique-lines].freeze
      def self.steps(value)
        raise ArgumentError, "1 to 8 supported transforms required" unless value.is_a?(Array) && value.size.between?(1, 8) && value.all? { |s| STEPS.include?(s) }
        value
      end
      def self.validate(raw)
        object = JSON.parse(Toolbox.bounded(raw, 4096), max_nesting: 8)
        raise ArgumentError, "invalid manifest" unless object.is_a?(Hash) && object.keys.sort == %w[id sdk steps] && object["sdk"] == VERSION && object["id"].is_a?(String) && object["id"].match?(/\A[a-z][a-z0-9_-]{0,63}\z/)
        steps(object["steps"])
        object
      end
      def self.execute(steps, text)
        Toolbox.run("pipeline", "run", [self.steps(steps).join(","), text])
      end
    end
  end
end
