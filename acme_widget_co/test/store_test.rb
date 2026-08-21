require_relative "test_helper"

class StoreTest < Minitest::Test
  def test_builds_a_basket_wired_with_the_acme_rules
    basket = Acme::Store.basket
    %w[B01 B01 R01 R01 R01].each { |code| basket.add(code) }

    assert_equal BigDecimal("98.27"), basket.total
  end

  def test_each_call_returns_a_fresh_basket
    Acme::Store.basket.add("R01")

    assert_equal BigDecimal("0"), Acme::Store.basket.total
  end
end
