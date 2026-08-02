# A tiny arithmetic calculator (no eval).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# One scan pulls out the only things that matter — numbers, operators, parens —
# and parse walks that list one precedence level at a time.
module Calculator
  PRECEDENCE = [["+", "-"], ["*", "/"]].freeze # loosest binding first

  module_function

  def calculate(source)
    parse(source.scan(%r{\d+|[-+*/()]})).round
  end

  def parse(tokens, level = 0)
    return factor(tokens) if level == PRECEDENCE.size

    value = parse(tokens, level + 1)
    while PRECEDENCE[level].include?(tokens.first)
      operator = tokens.shift
      right = parse(tokens, level + 1)
      value = case operator
              when "+" then value + right
              when "-" then value - right
              when "*" then value * right
              when "/" then value.fdiv(right)
              end
    end
    value
  end

  def factor(tokens)
    case (token = tokens.shift)
    when "-" then -factor(tokens)
    when "(" then parse(tokens).tap { tokens.shift } # drop the ")"
    else token.to_i
    end
  end
end

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each { |line| puts Calculator.calculate(line) }
end
