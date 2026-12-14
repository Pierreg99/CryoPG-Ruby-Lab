require "json"
require_relative "../lib/cryopg"
samples = 5.times.map do
  CryoPG::Performance.measure(iterations: 1000) { CryoPG::Core.summarize(1..100) }.fetch(:elapsed_seconds)
end
puts JSON.pretty_generate({ruby: RUBY_VERSION, platform: RUBY_PLATFORM, iterations: 1000, samples_seconds: samples, median_seconds: samples.sort[2]})
