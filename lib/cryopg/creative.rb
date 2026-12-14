module CryoPG
  module Creative
    class World
      attr_reader :position
      def initialize
        @position = [0, 0].freeze
      end
      def step(dx, dy)
        raise ArgumentError, "integer movement required" unless [dx, dy].all? { |v| v.is_a?(Integer) }
        @position = [position[0] + dx, position[1] + dy].freeze
      end
    end
  end
end
