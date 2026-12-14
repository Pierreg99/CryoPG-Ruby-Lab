require "coverage"
require "json"
Coverage.start(lines: true)
Dir.glob("test/*_test.rb").sort.each { |file| require_relative "../#{file}" }
Minitest.after_run do
  rows = Coverage.result.select { |path, _| path.include?("/lib/cryopg/") }
  counts = rows.values.flat_map { |entry| entry.fetch(:lines).compact }
  covered = counts.count(&:positive?)
  total = counts.size
  abort "No coverage collected" if total.zero?
  percent = 100.0 * covered / total
  File.write("coverage.json", JSON.pretty_generate({covered: covered, total: total, percent: percent}))
  puts "Core coverage: #{percent.round(2)}%"
  abort "Coverage below 65%" if percent < 65
end
