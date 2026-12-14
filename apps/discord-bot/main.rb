require_relative "../../lib/cryopg"
if ARGV.include?("--live")
  require "discordrb"
  token = ENV.fetch("DISCORD_BOT_TOKEN")
  bot = Discordrb::Bot.new(token: token)
  bot.message do |event|
    next if event.user.bot_account?
    response = CryoPG::Bot.reply(event.content)
    event.respond(response) if response
  end
  bot.run
else
  puts CryoPG::Bot.reply("!ping")
end
