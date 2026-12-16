#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require_relative "compiler"

begin
  abort "Usage: ruby runtime/frontend/omc.rb FILE" unless ARGV.length == 1
  source = File.binread(ARGV.first, RubyOM::Frontend::MAX_BYTES + 1)
  puts JSON.pretty_generate(RubyOM::Frontend::Compiler.new.compile(source))
rescue RubyOM::Frontend::Error => error
  warn JSON.generate(version: 1, error: error.to_h)
  exit 2
rescue SystemCallError => error
  warn JSON.generate(version: 1, error: { code: "io", message: error.message })
  exit 1
end
