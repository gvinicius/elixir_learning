require "bigdecimal"

module Acme
  module Delivery
    # Delivery strategy: charges the fee attached to the highest spend tier the
    # order reaches. Tiers are given as { minimum_spend => charge }, so the
    # thresholds live in configuration rather than in this class.
    #
    #   Tiered.new(0 => "4.95", 50 => "2.95", 90 => "0")
    #
    # Any object responding to #charge_for(subtotal) can replace it.
    class Tiered
      Tier = Struct.new(:minimum_spend, :charge)
      private_constant :Tier

      def initialize(tiers)
        @tiers = tiers
                 .map { |minimum, charge| Tier.new(BigDecimal(minimum.to_s), BigDecimal(charge.to_s)) }
                 .sort_by(&:minimum_spend)
                 .reverse
                 .freeze
        freeze
      end

      def charge_for(subtotal)
        tier = @tiers.find { |candidate| subtotal >= candidate.minimum_spend }
        tier ? tier.charge : BigDecimal(0)
      end
    end
  end
end
