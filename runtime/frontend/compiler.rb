# frozen_string_literal: true

require_relative "parser"

module RubyOM
  module Frontend
    IR_VERSION = 1

    class Compiler
      def compile(source)
        ast = Parser.new(Lexer.new(source).tokens).parse
        @instructions = []
        @locals = {}
        statements = ast.fetch(:statements)
        if statements.empty?
          emit("const", ast[:span], nil)
        else
          statements.each_with_index do |statement, index|
            lower(statement)
            emit("drop", statement[:span]) unless index == statements.length - 1
          end
        end
        emit("return", ast[:span])
        ir = { version: IR_VERSION, instructions: @instructions }
        ir[:max_stack] = Verifier.verify(ir)
        { version: 1, ast: ast, ir: ir }
      end

      private

      def emit(op, span, *args)
        @instructions << { op: op, args: args, span: span }
      end

      def lower(node)
        span = node[:span]
        case node[:type]
        when "literal"
          emit("const", span, node[:value])
        when "local"
          name = node[:name]
          raise Error.new("undefined_local", "local must be assigned before use: #{name}", span) unless @locals.key?(name)
          emit("load", span, name)
        when "assign"
          lower(node[:value])
          @locals[node[:name]] = true
          emit("store", span, node[:name])
        when "group"
          lower(node[:expression])
        when "unary"
          lower(node[:operand])
          emit("unary", span, node[:operator])
        when "binary"
          lower(node[:left])
          lower(node[:right])
          emit("binary", span, node[:operator])
        end
      end
    end

    # Structural verifier for in-memory v1 IR, not an untrusted bytecode loader.
    class Verifier
      def self.verify(ir)
        raise ArgumentError, "unsupported IR version" unless ir[:version] == IR_VERSION
        instructions = ir.fetch(:instructions)
        raise ArgumentError, "invalid instruction stream" unless instructions.is_a?(Array) && instructions.size.between?(2, MAX_TOKENS * 2)
        depth = maximum = 0
        locals = {}
        instructions.each_with_index do |instruction, index|
          op, args = instruction.values_at(:op, :args)
          raise ArgumentError, "invalid operands" unless args.is_a?(Array)
          required, delta = case op
                            when "const"
                              raise ArgumentError, "invalid constant" unless args.size == 1 && [Integer, TrueClass, FalseClass, NilClass].include?(args.first.class)
                              [0, 1]
                            when "load", "store"
                              name = args.first
                              raise ArgumentError, "invalid local" unless args.size == 1 && name.is_a?(String) && name.match?(/\A[a-z_][a-zA-Z0-9_]*\z/)
                              if op == "load"
                                raise ArgumentError, "undefined local" unless locals.key?(name)
                                [0, 1]
                              else
                                locals[name] = true
                                [1, 0]
                              end
                            when "unary"
                              raise ArgumentError, "invalid unary" unless args.size == 1 && %w[+ -].include?(args.first)
                              [1, 0]
                            when "binary"
                              raise ArgumentError, "invalid binary" unless args.size == 1 && Parser::PRECEDENCE.key?(args.first)
                              [2, -1]
                            when "drop", "return"
                              raise ArgumentError, "unexpected operands" unless args.empty?
                              if op == "return"
                                raise ArgumentError, "invalid return" unless index == instructions.size - 1 && depth == 1
                              end
                              [1, -1]
                            else
                              raise ArgumentError, "unknown opcode"
                            end
          raise ArgumentError, "stack underflow" if depth < required
          depth += delta
          maximum = [maximum, depth].max
        end
        raise ArgumentError, "missing return" unless instructions.last[:op] == "return" && depth.zero?
        maximum
      end
    end
  end
end
