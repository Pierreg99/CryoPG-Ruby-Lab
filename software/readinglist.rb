#!/usr/bin/env ruby
require_relative "../lib/cryopg/software/cli"
args = ARGV.dup
prefix = args.first == "--data-dir" ? args.shift(2) : []
exit CryoPG::Software::CLI.run(prefix + ["readinglist"] + args)
