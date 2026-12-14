module CryoPG
  module Agents
    class Planner
      def initialize(provider: nil)
        @provider = provider || ->(goal) { ["Define: #{goal}", "Implement a bounded slice", "Run acceptance tests"] }
      end
      def plan(goal)
        raise ArgumentError, "goal must contain 1–500 characters" unless goal.is_a?(String) && goal.strip.size.between?(1, 500)
        steps = @provider.call(goal)
        raise TypeError, "provider must return strings" unless steps.is_a?(Array) && steps.all? { |s| s.is_a?(String) }
        { goal: goal, steps: steps, mode: "plan-only" }
      end
    end
  end
end
