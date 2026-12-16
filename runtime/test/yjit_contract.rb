abort "YJIT disabled" unless defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
def hot_sum(n)
  value = 0
  n.times { |i| value += i }
  value
end
100.times { abort "incorrect sum" unless hot_sum(100) == 4950 }
stats = RubyVM::YJIT.runtime_stats
abort "YJIT compilation not observed" unless stats.fetch(:compiled_iseq_count,0) > 0
puts "YJIT compiled ISeq count: #{stats[:compiled_iseq_count]}"
