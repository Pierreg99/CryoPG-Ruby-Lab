module CryoPG
  module API
    def self.health
      { status: "ok", service: "cryopg-ruby-lab", version: VERSION }
    end
    def self.response(path)
      path == "/health" ? [200, health] : [404, { error: "not_found" }]
    end
  end
end
