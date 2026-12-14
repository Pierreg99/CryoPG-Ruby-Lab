module CryoPG
  module Performance
    def self.measure(iterations: 100, &work)
      raise ArgumentError, "positive iterations required" unless iterations.is_a?(Integer) && iterations.positive?
      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      iterations.times(&work)
      { iterations: iterations, elapsed_seconds: Process.clock_gettime(Process::CLOCK_MONOTONIC) - start }
    end
  end
end
