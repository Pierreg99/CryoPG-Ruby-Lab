# RUBY-OM optional distribution standard library. No monkey patches.
require "json"
require "digest"
require "rbconfig"
module RubyOM
  module SDK
    API_VERSION = 2
    def self.info
      { distribution: defined?(RubyOM::DISTRIBUTION) ? RubyOM::DISTRIBUTION : "stock Ruby (SDK only)",
        native: defined?(RubyOM::PATCH_REVISION) == "constant",
        ruby: RUBY_VERSION, engine: RUBY_ENGINE, platform: RUBY_PLATFORM,
        sdk: API_VERSION, patch_revision: (RubyOM::PATCH_REVISION if defined?(RubyOM::PATCH_REVISION)), yjit: !!(defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?) }
    end
  end
  module Bytes
    def self.histogram(text)
      raise TypeError, "String required" unless text.is_a?(String)
      if RubyOM.respond_to?(:byte_histogram)
        RubyOM.byte_histogram(text)
      else
        counts = Array.new(256,0)
        text.each_byte { |byte| counts[byte] += 1 }
        counts
      end
    end
  end
  module Compiler
    def self.diagnostics(source)
      raise ArgumentError, "source must be UTF-8 String <= 65536 bytes" unless source.is_a?(String) && source.bytesize <= 65_536 && source.valid_encoding? && source.encoding == Encoding::UTF_8
      require "prism"
      result = Prism.parse(source)
      { format: "ruby-om-diagnostics-v1", ruby: RUBY_VERSION, success: result.success?,
        ast_type: result.value.type,
        errors: result.errors.map { |error| {message: error.message, line: error.location.start_line, column: error.location.start_column, length: error.location.length} } }
    rescue LoadError
      raise NotImplementedError, "Prism required"
    end
    def self.inspect_source(source)
      raise ArgumentError, "source must be a String <= 65536 bytes" unless source.is_a?(String) && source.bytesize <= 65_536
      raise NotImplementedError, "CRuby instruction sequence required" unless defined?(RubyVM::InstructionSequence)
      iseq = RubyVM::InstructionSequence.compile(source, "(ruby-om)", "(ruby-om)", 1)
      { ruby: RUBY_VERSION, format: "CRuby ISeq diagnostic (not portable bytecode)", disassembly: iseq.disasm }
    end
  end
  module Package
    def self.manifest(path)
      raise ArgumentError, "regular file required" unless File.file?(path)
      {format: "ruby-om-package-v1", name: File.basename(path), bytes: File.size(path), sha256: Digest::SHA256.file(path).hexdigest}
    end
    def self.verify_manifest(path, record)
      raise ArgumentError, "invalid manifest" unless record.is_a?(Hash) && record.keys.sort == %w[bytes format name sha256] && record["format"] == "ruby-om-package-v1" && record["bytes"].is_a?(Integer) && record["bytes"] >= 0
      checked = verify(path,record["sha256"])
      checked.merge(verified: checked[:verified] && checked[:bytes] == record["bytes"] && File.basename(path) == record["name"])
    end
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
