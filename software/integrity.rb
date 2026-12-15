#!/usr/bin/env ruby
require_relative "../lib/cryopg/software/cli"
args = ARGV.dup
prefix = []
if args.first == "--data-dir"
  prefix = args.shift(2)
end
exit CryoPG::Software::CLI.run(prefix + ["integrity"] + args)
