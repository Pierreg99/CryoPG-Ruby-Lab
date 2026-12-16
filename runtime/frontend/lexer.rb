# frozen_string_literal: true

require "strscan"

module RubyOM
  module Frontend
    MAX_BYTES = 65_536
    MAX_TOKENS = 2_048
    MAX_DEPTH = 40
    Token = Struct.new(:kind, :value, :span, keyword_init: true)

    class Error < StandardError
      attr_reader :code, :span
      def initialize(code, message, span)
        @code, @span = code, span
        super(message)
      end
      def to_h
        { code: code, message: message, span: span }
      end
    end

    class Lexer
      KEYWORDS = { "true" => :true, "false" => :false, "nil" => :nil }.freeze
      OPERATORS = %w[== != <= >= + - * / % < > = ( ) ;].freeze

      def initialize(source)
        @source = source.dup.force_encoding(Encoding::UTF_8)
        @scanner = StringScanner.new(@source)
        @line = 1
        @column = 1
        @tokens = []
      end

      def tokens
        fail_at("source_limit", "source exceeds byte limit") if @source.bytesize > MAX_BYTES
        fail_at("encoding", "invalid UTF-8") unless @source.valid_encoding?
        until @scanner.eos?
          start = location
          if (text = @scanner.scan(/[ \t]+|#[^\r\n]*/))
            @column += text.bytesize
            next
          end
          if (text = @scanner.scan(/\r?\n/))
            @line += 1
            @column = 1
            emit(:separator, text, start)
          elsif (text = @scanner.scan(/[0-9]+/))
            @column += text.bytesize
            fail_at("integer_limit", "integer exceeds 128 digits", start) if text.bytesize > 128
            fail_at("integer_format", "leading zero is outside the subset", start) if text.size > 1 && text.start_with?("0")
            emit(:integer, Integer(text, 10), start)
          elsif (text = @scanner.scan(/[a-z_][a-zA-Z0-9_]*/))
            @column += text.bytesize
            emit(KEYWORDS.fetch(text, :identifier), text, start)
          elsif (text = @scanner.scan(/==|!=|<=|>=|[+\-*\/%<>=();]/))
            @column += text.bytesize
            emit(text == ";" ? :separator : text, text, start)
          else
            fail_at("unexpected_character", "unsupported character", start)
          end
        end
        emit(:eof, nil, location)
        @tokens.freeze
      end

      private

      def location
        { offset: @scanner.pos, line: @line, column: @column }
      end

      def emit(kind, value, start)
        fail_at("token_limit", "too many tokens", start) if @tokens.length >= MAX_TOKENS
        @tokens << Token.new(kind: kind, value: value, span: { start: start, end: location })
      end

      def fail_at(code, message, start = location)
        raise Error.new(code, message, { start: start, end: location })
      end
    end
  end
end
