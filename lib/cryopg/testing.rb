module CryoPG
  module Testing
    def self.contract?(response)
      response.is_a?(Array) && response.size == 2 &&
        response[0].is_a?(Integer) && response[0].between?(100, 599) &&
        response[1].is_a?(Hash)
    end
  end
end
