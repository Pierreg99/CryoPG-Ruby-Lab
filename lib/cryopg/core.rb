module CryoPG
  module Core
    def self.summarize(values)
      count = 0
      sum = 0
      values.each do |value|
        raise ArgumentError, "numeric values required" unless value.is_a?(Numeric)
        count += 1
        sum += value
      end
      { count: count, sum: sum, mean: count.zero? ? nil : sum.fdiv(count) }
    end
  end
end
