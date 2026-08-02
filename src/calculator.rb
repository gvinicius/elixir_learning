# A tiny arithmetic calculator (no eval).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# One scan pulls out the only things that matter — numbers, operators, parens —
# and three rules walk that list following the usual precedence.
module Calculator
  module_function

  def calculate(source)
    expression(source.scan(%r{\d+|[-+*/()]})).round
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
    case (token = tokens.shift)
    when "-" then -factor(tokens)
    when "(" then expression(tokens).tap { tokens.shift } # drop the ")"
    else token.to_i
    end
  end

  def apply(operator, left, right)
    case operator
    when "+" then left + right
    when "-" then left - right
    when "*" then left * right
    when "/" then left.fdiv(right)
    end
  end
end

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each { |line| puts Calculator.calculate(line) }
end
