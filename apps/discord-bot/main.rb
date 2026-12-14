require_relative "../../lib/cryopg"
require_relative "../../lib/cryopg/rate_limit"
if ARGV.include?("--live")
  require "discordrb"
  token = ENV.fetch("DISCORD_BOT_TOKEN")
  bot = Discordrb::Bot.new(token: token)
  limiter = CryoPG::RateLimit.new(limit: 10, window: 60)
  bot.message do |event|
    next if event.user.bot_account?
    response = CryoPG::Bot.reply(event.content)
    event.respond(response) if response && limiter.allow?
  end
  bot.run
else
  puts CryoPG::Bot.reply("!ping")
end
