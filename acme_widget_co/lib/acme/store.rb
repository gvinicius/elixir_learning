require "bigdecimal"

module Acme
  # The one place that knows Acme Widget Co's actual catalogue, delivery tiers
  # and offers. Everything else takes these as arguments, so a different store
  # is a different Store, not a change to Basket.
  class Store
    CATALOGUE = [
      { code: "R01", price: "32.95" },
      { code: "G01", price: "24.95" },
      { code: "B01", price: "7.95" }
    ].freeze

    DELIVERY_TIERS = { 0 => "4.95", 50 => "2.95", 90 => "0" }.freeze

    def self.basket
      new.basket
    end

    def basket
      Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
    end

    private

    def catalogue
      Catalogue.new(CATALOGUE.map { |attributes| Product.new(**attributes) })
    end

    def delivery_rules
      Delivery::Tiered.new(DELIVERY_TIERS)
    end

    def offers
      [Offers::BuyOneGetOneHalfPrice.new(product_code: "R01")]
    end
  end
end
