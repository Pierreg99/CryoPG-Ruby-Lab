require "net/http"
require "json"
require "uri"
require_relative "rate_limit"
module CryoPG
  module LLM
    class OpenAIProvider
      ENDPOINT = URI("https://api.openai.com/v1/chat/completions").freeze
      def initialize(api_key:, model:, transport: nil, limiter: RateLimit.new(limit: 5, window: 60))
        raise ArgumentError, "key and model required" if api_key.to_s.empty? || model.to_s.empty?
        @key, @model = api_key, model
        @transport = transport || method(:request)
        @limiter = limiter
      end
      def call(goal)
        raise IOError, "local request limit exceeded" unless @limiter.allow?
        payload = { model: @model, messages: [
          { role: "system", content: "Return a JSON object with a steps array of at most 5 short strings. Plan only; do not perform actions." },
          { role: "user", content: goal }
        ], max_completion_tokens: 500, response_format: { type: "json_object" } }
        result = @transport.call(payload)
        steps = JSON.parse(result.fetch("choices").first.fetch("message").fetch("content")).fetch("steps")
        raise TypeError, "invalid steps" unless steps.is_a?(Array) && steps.size.between?(1, 5) && steps.all? { |s| s.is_a?(String) && s.size <= 500 }
        steps
      end
      private
      def request(payload)
        request = Net::HTTP::Post.new(ENDPOINT)
        request["Authorization"] = "Bearer #{@key}"
        request["Content-Type"] = "application/json"
        request.body = JSON.generate(payload)
        response = Net::HTTP.start(ENDPOINT.host, ENDPOINT.port, use_ssl: true, open_timeout: 5, read_timeout: 20) { |http| http.request(request) }
        raise IOError, "provider request failed: HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end
    end
  end
end
