require "bigdecimal"

module Acme
  module Offers
    # Offer strategy: "buy one <product>, get the second half price". Every
    # second matching unit is half off, so four reds discount two halves.
    #
    # Offers are asked for a discount rather than asked to rewrite the basket,
    # which keeps them independent of each other and of the delivery rules.
    # Any object responding to #discount(products) can be used as an offer.
    class BuyOneGetOneHalfPrice
      def initialize(product_code:)
        @product_code = product_code.to_s.upcase
        freeze
      end

      def discount(products)
        matching = products.select { |product| product.code == @product_code }
        return BigDecimal(0) if matching.size < 2

        discounted_units = matching.size / 2
        discounted_units * (matching.first.price / 2)
      end
    end
  end
end
