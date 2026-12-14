module CryoPG
  class RateLimit
    def initialize(limit:, window:, clock: -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) })
      raise ArgumentError unless limit.is_a?(Integer) && limit.positive? && window.positive?
      @limit, @window, @clock = limit, window, clock
      @events = []
      @mutex = Mutex.new
    end
    def allow?
      @mutex.synchronize do
        now = @clock.call
        @events.shift while @events.first && @events.first <= now - @window
        return false if @events.size >= @limit
        @events << now
        true
      end
    end
  end
end
