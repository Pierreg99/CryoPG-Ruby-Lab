require "date"
require_relative "store"

module CryoPG
  module Software
    module Catalog
      def self.text(value, label, max = 500)
        raise ArgumentError, "#{label} required (max #{max} characters)" unless value.is_a?(String) && value.strip.size.between?(1, max)
        value.strip
      end

      def self.integer(value, label, minimum: 0)
        number = Integer(value, 10)
        raise ArgumentError, "#{label} must be >= #{minimum}" if number < minimum
        number
      end

      def self.money(value)
        raise ArgumentError, "amount must be decimal with at most two places" unless value.to_s.match?(/\A-?\d+(?:\.\d{1,2})?\z/)
        negative = value.start_with?("-")
        whole, fraction = value.delete_prefix("-").split(".", 2)
        cents = Integer(whole, 10) * 100 + Integer((fraction || "").ljust(2, "0"), 10)
        negative ? -cents : cents
      end

      class Tasks
        def initialize(store) = @store = store
        def add(title, due = nil)
          due = Date.iso8601(due).iso8601 if due
          @store.add("title" => Catalog.text(title, "title"), "due" => due, "done" => false)
        end
        def list = @store.read
        def done(id) = @store.change(id) { |row| row["done"] = true }
        def delete(id) = @store.delete(id)
      end

      class Notes
        def initialize(store) = @store = store
        def add(title, body) = @store.add("title" => Catalog.text(title, "title"), "body" => Catalog.text(body, "body", 20_000))
        def list = @store.read
        def search(query)
          term = Catalog.text(query, "query").downcase
          list.select { |r| [r["title"], r["body"]].any? { |s| s.downcase.include?(term) } }
        end
        def delete(id) = @store.delete(id)
      end

      class Inventory
        def initialize(store) = @store = store
        def add(name, quantity, unit_price)
          price = Catalog.money(unit_price)
          raise ArgumentError, "negative price" if price.negative?
          @store.add("name" => Catalog.text(name, "name"), "quantity" => Catalog.integer(quantity, "quantity"), "unit_cents" => price)
        end
        def list = @store.read
        def adjust(id, delta)
          @store.change(id) do |r|
            next_quantity = r.fetch("quantity") + Integer(delta, 10)
            raise ArgumentError, "insufficient stock" if next_quantity.negative?
            r["quantity"] = next_quantity
          end
        end
        def total = { "value_cents" => list.sum { |r| r.fetch("quantity") * r.fetch("unit_cents") } }
        def delete(id) = @store.delete(id)
      end

      class Budget
        def initialize(store) = @store = store
        def add(category, amount, date)
          @store.add("category" => Catalog.text(category, "category"), "cents" => Catalog.money(amount), "date" => Date.iso8601(date).iso8601)
        end
        def list = @store.read
        def report(month)
          raise ArgumentError, "expected YYYY-MM" unless month.match?(/\A\d{4}-(0[1-9]|1[0-2])\z/)
          rows = list.select { |r| r.fetch("date").start_with?(month + "-") }
          groups = rows.group_by { |r| r.fetch("category") }.transform_values { |v| v.sum { |r| r.fetch("cents") } }
          { "month" => month, "income_cents" => rows.sum { |r| [r.fetch("cents"), 0].max }, "expense_cents" => -rows.sum { |r| [r.fetch("cents"), 0].min }, "balance_cents" => rows.sum { |r| r.fetch("cents") }, "categories" => groups }
        end
        def delete(id) = @store.delete(id)
      end
    end
  end
end
