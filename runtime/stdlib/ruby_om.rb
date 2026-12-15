# RUBY-OM optional distribution standard library. No monkey patches.
require "json"
require "digest"
require "rbconfig"
module RubyOM
  module SDK
    API_VERSION = 1
    def self.info
      { distribution: defined?(RubyOM::DISTRIBUTION) ? RubyOM::DISTRIBUTION : "stock Ruby (SDK only)",
        native: defined?(RubyOM::PATCH_REVISION) == "constant",
        ruby: RUBY_VERSION, engine: RUBY_ENGINE, platform: RUBY_PLATFORM,
        sdk: API_VERSION, yjit: !!(defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?) }
    end
  end
  module Compiler
    def self.inspect_source(source)
      raise ArgumentError, "source must be a String <= 65536 bytes" unless source.is_a?(String) && source.bytesize <= 65_536
      raise NotImplementedError, "CRuby instruction sequence required" unless defined?(RubyVM::InstructionSequence)
      iseq = RubyVM::InstructionSequence.compile(source, "(ruby-om)", "(ruby-om)", 1)
      { ruby: RUBY_VERSION, format: "CRuby ISeq diagnostic (not portable bytecode)", disassembly: iseq.disasm }
    end
  end
  module Package
    def self.verify(path, expected)
      raise ArgumentError, "SHA-256 required" unless expected.is_a?(String) && expected.match?(/\A[0-9a-f]{64}\z/i)
      raise ArgumentError, "regular file required" unless File.file?(path)
      actual = Digest::SHA256.file(path).hexdigest
      { verified: actual == expected.downcase, sha256: actual, bytes: File.size(path) }
    end
  end
  module Policy
    PROFILES = {"compat"=>[], "jit"=>["--yjit"], "diagnostic"=>["--disable-gems"]}.freeze
    def self.flags(profile)
      PROFILES.fetch(profile) { raise ArgumentError, "unknown runtime profile" }.dup
    end
  end
end
