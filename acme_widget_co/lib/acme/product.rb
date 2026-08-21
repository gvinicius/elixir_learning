require "bigdecimal"

module Acme
  # An immutable catalogue entry. Prices are BigDecimal so that money is never
  # subject to binary floating point drift.
  class Product
    attr_reader :code, :price

    def initialize(code:, price:)
      @code = code.to_s.upcase
      @price = BigDecimal(price.to_s)
      freeze
    end

    def ==(other)
      other.is_a?(Product) && code == other.code && price == other.price
    end
    alias eql? ==

    def hash
      [code, price].hash
    end
  end
end
