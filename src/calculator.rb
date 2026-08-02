# A tiny recursive-descent arithmetic calculator (no eval, no regex).
#
#   Calculator.calculate("2 + 3 * (4 - 1) / 2")  # => 7
#
# Arithmetic runs on Rational, so nothing is lost between steps ("1 / 2 * 4"
# is 2, not 0); only the final result is rounded to an Integer.
module Calculator
  LEVELS = [["+", "-"], ["*", "/"]].freeze # lowest precedence first
  DIGITS = "0123456789"

  module_function

  def calculate(source)
    tokens = tokenize(source)
    value = parse(tokens)
    raise ArgumentError, "unexpected #{tokens.first.inspect}" if tokens.any?

    value.round
  end

  # Consecutive digits glue together into one number; anything else stands alone.
  def tokenize(source)
    source.chars.chunk_while { |a, b| numeric?(a) && numeric?(b) }.filter_map do |chars|
      token = chars.join
      next Rational(token) if DIGITS.include?(token[0]) # "2.5" is fine, a bare "." is not

      token unless token.strip.empty?
    end
  end

  def numeric?(char)
    DIGITS.include?(char) || char == "."
  end

  def parse(tokens, level = 0)
    return atom(tokens) if level == LEVELS.size

    value = parse(tokens, level + 1)
    value = apply(tokens.shift, value, parse(tokens, level + 1)) while LEVELS[level].include?(tokens.first)
    value
  end

  def apply(operator, left, right)
    case operator
    when "+" then left + right
    when "-" then left - right
    when "*" then left * right
    when "/" then left / right
    end
  end

  def atom(tokens)
    case (token = tokens.shift)
    when Numeric then token
    when "+" then atom(tokens)
    when "-" then -atom(tokens)
    when "(" then parse(tokens).tap { tokens.shift == ")" or raise ArgumentError, "missing closing parenthesis" }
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
