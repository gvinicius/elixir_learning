# A tiny arithmetic calculator (no eval).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# Numbers are kept as Rational while parsing, so intermediate steps stay exact
# ("1 / 2 * 4" is 2, not 0), and the final result is rounded to an Integer.
module Calculator
  module_function

  def calculate(source)
    tokens = source.scan(%r{\d+|[-+*/()]|\S})
    value = expression(tokens)
    raise ArgumentError, "unexpected #{tokens.first.inspect}" if tokens.any?

    value.round
  end

  # expression := term (("+" | "-") term)*
  def expression(tokens)
    value = term(tokens)
    value = apply(tokens.shift, value, term(tokens)) while ["+", "-"].include?(tokens.first)
    value
  end

  # term := factor (("*" | "/") factor)*
  def term(tokens)
    value = factor(tokens)
    value = apply(tokens.shift, value, factor(tokens)) while ["*", "/"].include?(tokens.first)
    value
  end

  # factor := "-" factor | "(" expression ")" | number
  def factor(tokens)
    token = tokens.shift
    case token
    when "-"
      -factor(tokens)
    when "("
      value = expression(tokens)
      raise ArgumentError, "missing closing parenthesis" unless tokens.shift == ")"

      value
    when /\A\d/
      Rational(token)
    else
      raise ArgumentError, "unexpected #{token.inspect}"
    end
  end

  def apply(operator, left, right)
    case operator
    when "+" then left + right
    when "-" then left - right
    when "*" then left * right
    when "/" then left / right
    end
  end
end

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each do |line|
    puts Calculator.calculate(line)
  rescue ArgumentError, ZeroDivisionError => e
    warn "error: #{e.message}"
  end
end
