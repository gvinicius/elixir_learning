require_relative "../test_helper"

class TieredDeliveryTest < Minitest::Test
  def setup
    @delivery = Acme::Delivery::Tiered.new(0 => "4.95", 50 => "2.95", 90 => "0")
  end

  def test_charges_the_lowest_tier_for_a_small_order
    assert_equal BigDecimal("4.95"), @delivery.charge_for(BigDecimal("32.90"))
  end

  def test_charges_the_middle_tier_from_its_threshold_upwards
    assert_equal BigDecimal("2.95"), @delivery.charge_for(BigDecimal("50"))
    assert_equal BigDecimal("2.95"), @delivery.charge_for(BigDecimal("89.99"))
  end

  def test_is_free_at_and_above_the_top_threshold
    assert_equal BigDecimal("0"), @delivery.charge_for(BigDecimal("90"))
    assert_equal BigDecimal("0"), @delivery.charge_for(BigDecimal("120"))
  end

  def test_tiers_may_be_given_in_any_order
    delivery = Acme::Delivery::Tiered.new(90 => "0", 0 => "4.95", 50 => "2.95")

    assert_equal BigDecimal("2.95"), delivery.charge_for(BigDecimal("57.90"))
  end

  def test_charges_nothing_when_no_tier_matches
    delivery = Acme::Delivery::Tiered.new(10 => "4.95")

    assert_equal BigDecimal("0"), delivery.charge_for(BigDecimal("5"))
  end
end
