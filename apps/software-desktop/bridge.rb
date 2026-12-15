require "base64"
require_relative "../../lib/cryopg/software/cli"
abort "expected tool and action" unless ARGV.size == 2
data = STDIN.read(300_001)
abort "request too large" if data.bytesize > 300_000
begin
  args = data.split("\n", -1)
  abort "too many arguments" if args.size > 3
  args = [] if data.empty?
  args = args.map { |a| Base64.strict_decode64(a).force_encoding(Encoding::UTF_8) }
  abort "invalid encoding" unless args.all?(&:valid_encoding?)
  exit CryoPG::Software::CLI.run(ARGV + args)
rescue ArgumentError => e
  abort e.message
end
