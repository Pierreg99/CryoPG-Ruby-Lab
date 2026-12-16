# frozen_string_literal: true

require_relative "lexer"

module RubyOM
  module Frontend
    class Parser
      PRECEDENCE = { "==" => 1, "!=" => 1, "<" => 2, ">" => 2,
                     "<=" => 2, ">=" => 2, "+" => 3, "-" => 3,
                     "*" => 4, "/" => 4, "%" => 4 }.freeze

      def initialize(tokens)
        @tokens = tokens
        @index = 0
      end

      def parse
        statements = []
        separators
        until current.kind == :eof
          statements << statement
          break if current.kind == :eof
          error("expected_separator", "expected newline or semicolon") unless current.kind == :separator
          separators
        end
        span = { start: @tokens.first.span[:start], end: current.span[:end] }
        { type: "program", statements: statements, span: span }
      end

      private

      def current
        @tokens.fetch(@index)
      end

      def take
        token = current
        @index += 1 unless token.kind == :eof
        token
      end

      def separators
        take while current.kind == :separator
      end

      def error(code, message, token = current)
        raise Error.new(code, message, token.span)
      end

      def node(type, span, children: [], **fields)
        depth = 1 + (children.map { |child| child.fetch(:depth) }.max || 0)
        raise Error.new("depth_limit", "AST exceeds nesting limit", span) if depth > MAX_DEPTH
        { type: type, span: span, depth: depth, **fields }
      end

      def join(left, right)
        { start: left[:start], end: right[:end] }
      end

      def statement
        if current.kind == :identifier && @tokens[@index + 1]&.kind == "="
          name = take
          take
          value = expression(1, 0)
          node("assign", join(name.span, value[:span]), children: [value], name: name.value, value: value)
        else
          expression(1, 0)
        end
      end

      def expression(minimum, nesting)
        error("depth_limit", "expression exceeds nesting limit") if nesting >= MAX_DEPTH
        left = prefix(nesting)
        while (precedence = PRECEDENCE[current.kind]) && precedence >= minimum
          operator = take
          right = expression(precedence + 1, nesting + 1)
          left = node("binary", join(left[:span], right[:span]), children: [left, right],
                      operator: operator.value, left: left, right: right)
        end
        left
      end

      def prefix(nesting)
        token = take
        case token.kind
        when :integer
          node("literal", token.span, value: token.value)
        when :true, :false, :nil
          node("literal", token.span, value: { true: true, false: false, nil: nil }.fetch(token.kind))
        when :identifier
          node("local", token.span, name: token.value)
        when "+", "-"
          operand = expression(5, nesting + 1)
          node("unary", join(token.span, operand[:span]), children: [operand], operator: token.value, operand: operand)
        when "("
          inner = expression(1, nesting + 1)
          error("expected_close", "expected closing parenthesis") unless current.kind == ")"
          close = take
          node("group", join(token.span, close.span), children: [inner], expression: inner)
        else
          error("expected_expression", "expected a subset expression", token)
        end
      end
    end
  end
end
