# A tiny arithmetic calculator (no eval).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# Subtraction is just adding a negated term and division is just multiplying by
# a reciprocal, so each level collects its atoms and reduces them at the end.
module Calculator
  module_function

  def calculate(source)
    expression(source.scan(%r{\d+|\S})).round
  end

  # A sum of terms, the ones after a "-" negated.
  def expression(tokens)
    terms = [term(tokens)]
    terms << (tokens.shift == "+" ? term(tokens) : -term(tokens)) while ["+", "-"].include?(tokens.first)
    terms.sum
  end

  # A product of factors, the ones after a "/" inverted.
  def term(tokens)
    factors = [factor(tokens)]
    factors << (tokens.shift == "*" ? factor(tokens) : 1.0 / factor(tokens)) while ["*", "/"].include?(tokens.first)
    factors.reduce(:*)
  end

  def factor(tokens)
    case (token = tokens.shift)
    when "-" then -factor(tokens)
    when "(" then expression(tokens).tap { tokens.shift } # drop the ")"
    else token.to_i
    end
  end
end

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each { |line| puts Calculator.calculate(line) }
end
