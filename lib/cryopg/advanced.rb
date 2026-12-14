module CryoPG
  module Advanced
    Record = Data.define(:name, :score)
    def self.label(record)
      case record
      in Record(name:, score: 90..) then "excellent: #{name}"
      in Record(name:, score: Integer) then "score: #{name}"
      else "unknown"
      end
    end
    def self.lazy_squares(limit)
      (1..).lazy.map { |n| n * n }.take(limit).force
    end
    def self.parallel_map(items, workers: 2, &work)
      raise ArgumentError, "workers must be positive" unless workers.is_a?(Integer) && workers.positive?
      jobs = Queue.new
      items.each_with_index { |item, i| jobs << [i, item] }
      workers.times { jobs << nil }
      output = Array.new(items.size)
      threads = workers.times.map do
        Thread.new do
          while (job = jobs.pop)
            index, item = job
            output[index] = work.call(item)
          end
        end
      end
      threads.each(&:value)
      output
    end
    module StringRefinement
      refine String do
        def cryo_slug
          downcase.strip.gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
        end
      end
    end
    class Settings
      def self.field(name, default:)
        define_method(name) { @values.fetch(name, default) }
      end
      field :theme, default: "ruby"
      def initialize(values = {})
        @values = values.dup.freeze
      end
    end
  end
end
