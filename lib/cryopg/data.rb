require "csv"
module CryoPG
  module Data
    def self.aggregate(csv)
      rows = CSV.parse(csv, headers: true)
      rows.each_with_object(Hash.new(0)) do |row, totals|
        category = row.fetch("category")
        raise ArgumentError, "missing category" if category.nil? || category.empty?
        totals[category] += Integer(row.fetch("amount"), 10)
      end
    end
  end
end
