# A tiny recursive-descent arithmetic calculator (no eval).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# Arithmetic runs on Rational, so nothing is lost between steps ("1 / 2 * 4"
# is 2, not 0); only the final result is rounded to an Integer.
module Calculator
  LEVELS = [%w[+ -], %w[* /]].freeze # lowest precedence first

  module_function

  def calculate(source)
    tokens = source.scan(%r{\d+(?:\.\d+)?|[-+*/()]|\S})
    value = parse(tokens)
    raise ArgumentError, "unexpected #{tokens.first.inspect}" if tokens.any?

    value.round
  end

  def parse(tokens, level = 0)
    return atom(tokens) if level == LEVELS.size

    value = parse(tokens, level + 1)
    value = value.public_send(tokens.shift, parse(tokens, level + 1)) while LEVELS[level].include?(tokens.first)
    value
  end

  def atom(tokens)
    case (token = tokens.shift)
    when "-" then -atom(tokens)
    when "+" then atom(tokens)
    when "(" then parse(tokens).tap { tokens.shift == ")" or raise ArgumentError, "missing closing parenthesis" }
    when /\A\d/ then Rational(token)
    else raise ArgumentError, "unexpected #{token.inspect}"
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
