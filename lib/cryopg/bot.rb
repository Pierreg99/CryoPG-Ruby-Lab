module CryoPG
  module Bot
    def self.reply(message)
      case message.to_s.strip
      when "!ping" then "pong"
      when "!help" then "Commands: !ping, !help"
      else nil
      end
    end
  end
end
