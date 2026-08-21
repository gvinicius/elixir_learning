require "bigdecimal"

module Acme
  # The basket knows how to combine three collaborators, all injected:
  #
  #   catalogue      - answers #fetch(code) with a Product
  #   delivery_rules - answers #charge_for(subtotal) with a charge
  #   offers         - each answers #discount(products) with an amount off
  #
  # It owns no pricing policy of its own, so a new offer or a change to the
  # delivery thresholds never touches this class.
  class Basket
    def initialize(catalogue:, delivery_rules:, offers: [])
      @catalogue = catalogue
      @delivery_rules = delivery_rules
      @offers = offers
      @products = []
    end

    # Returns self so adds can be chained.
    def add(code)
      @products << @catalogue.fetch(code)
      self
    end

    def total
      # Nothing ordered, nothing delivered: an empty basket is not charged the
      # bottom delivery tier.
      return BigDecimal(0) if @products.empty?

      goods = subtotal
      truncate_to_cents(goods + @delivery_rules.charge_for(goods))
    end

    private

    def subtotal
      @products.sum(BigDecimal(0), &:price) - discounts
    end

    def discounts
      @offers.sum(BigDecimal(0)) { |offer| offer.discount(@products) }
    end

    # Half-price offers produce fractions of a cent. The worked examples round
    # those down (R01, R01 is $54.375 -> $54.37), so the customer is never
    # charged for a fraction of a cent.
    def truncate_to_cents(amount)
      amount.floor(2)
    end
  end
end
