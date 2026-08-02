# A tiny recursive-descent arithmetic calculator (no eval, no Kernel tricks).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 6.5
#
# Grammar:
#   expression := term (("+" | "-") term)*
#   term       := factor (("*" | "/") factor)*
#   factor     := ("+" | "-") factor | "(" expression ")" | number
module Calculator
  Error = Class.new(StandardError)

  module_function

  def calculate(input)
    tokens = tokenize(input)
    value = expression(tokens)
    raise Error, "unexpected #{tokens.first.inspect}" unless tokens.empty?

    value
  end

  def tokenize(input)
    input.scan(%r{\d+(?:\.\d+)?|[-+*/()]|\S}).map do |token|
      next token unless token.start_with?(/\d/)

      token.include?(".") ? token.to_f : token.to_i
    end
  end

  def expression(tokens)
    value = term(tokens)
    while ["+", "-"].include?(tokens.first)
      op = tokens.shift
      rhs = term(tokens)
      value = op == "+" ? value + rhs : value - rhs
    end
    value
  end

  def term(tokens)
    value = factor(tokens)
    while ["*", "/"].include?(tokens.first)
      op = tokens.shift
      rhs = factor(tokens)
      raise Error, "division by zero" if op == "/" && rhs.zero?

      # fdiv so that 7 / 2 is 3.5 and not Ruby's integer division 3.
      value = op == "*" ? value * rhs : value.fdiv(rhs)
    end
    value
  end

  def factor(tokens)
    case tokens.first
    when "+" then tokens.shift and factor(tokens)
    when "-" then tokens.shift and -factor(tokens)
    when "(" then parenthesized(tokens)
    when Numeric then tokens.shift
    else raise Error, "unexpected #{tokens.first.inspect}"
    end
  end

  def parenthesized(tokens)
    tokens.shift
    value = expression(tokens)
    raise Error, "missing closing parenthesis" unless tokens.shift == ")"

    value
  end
end

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each do |line|
    puts Calculator.calculate(line)
  rescue Calculator::Error => e
    warn "error: #{e.message}"
  end
end
