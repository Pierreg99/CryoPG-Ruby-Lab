module CryoPG
  module Core
    def self.summarize(values)
      raise ArgumentError, "numeric values required" unless values.all? { |v| v.is_a?(Numeric) }
      { count: values.size, sum: values.sum, mean: values.empty? ? nil : values.sum.fdiv(values.size) }
    end
  end
end
