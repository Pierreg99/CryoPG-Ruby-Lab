module CryoPG
  module Automation
    def self.run(tasks)
      tasks.map do |name, action|
        begin
          { name: name, status: :ok, result: action.call }
        rescue StandardError => e
          { name: name, status: :failed, error: e.class.name }
        end
      end
    end
  end
end
