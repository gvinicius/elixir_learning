# A tiny arithmetic calculator (no eval).
#
#   calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# One scan pulls out the only things that matter — numbers, operators, parens —
# and parse walks that list one precedence level at a time.

PRECEDENCE = [["+", "-"], ["*", "/"]].freeze # loosest binding first

def calculate(source)
  parse(source.scan(%r{\d+|[-+*/()]})).round
end

def parse(tokens, level = 0)
  return factor(tokens) if level == PRECEDENCE.size

  value = parse(tokens, level + 1)
  # A "(" where an operator belongs means multiply: "(2-0)(6/2)" is "(2-0)*(6/2)".
  implicit = level == PRECEDENCE.size - 1
  while PRECEDENCE[level].include?(tokens.first) || (implicit && tokens.first == "(")
    operator = tokens.first == "(" ? "*" : tokens.shift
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

# Usage: ruby calculator.rb "1 + 2 * 3"   or   ruby calculator.rb  (reads stdin)
if __FILE__ == $PROGRAM_NAME
  lines = ARGV.empty? ? $stdin.each_line : [ARGV.join(" ")]
  lines.each { |line| puts calculate(line) }
end
