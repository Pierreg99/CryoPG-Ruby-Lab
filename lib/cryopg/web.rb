module CryoPG
  module Web
    def self.greeting(name)
      require "cgi"
      "Hello, #{CGI.escapeHTML(name.to_s)}!"
    end
  end
end
