module CryoPG
  module Jobs
    class Runner
      def initialize(attempts: 3, sleeper: ->(seconds) { sleep(seconds) })
        raise ArgumentError, "attempts must be positive" unless attempts.is_a?(Integer) && attempts.positive?
        @attempts, @sleeper = attempts, sleeper
        @results = {}
      end
      # In-process only; not a durable or distributed idempotency store.
      def run(key)
        return @results[key] if @results.key?(key)
        count = 0
        begin
          count += 1
          @results[key] = yield
        rescue IOError
          raise if count >= @attempts
          @sleeper.call(0.01 * count)
          retry
        end
      end
    end
    class Schedule
      def initialize
        @entries = []
      end
      def add(at:, key:, &work)
        @entries << [at, key, work]
      end
      def due(now:, runner:)
        ready, @entries = @entries.partition { |at, _, _| at <= now }
        ready.sort_by(&:first).map { |_, key, work| runner.run(key, &work) }
      end
    end
  end
end
