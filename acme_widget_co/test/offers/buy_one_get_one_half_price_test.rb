require_relative "../test_helper"

class BuyOneGetOneHalfPriceTest < Minitest::Test
  def setup
    @red = Acme::Product.new(code: "R01", price: "32.95")
    @green = Acme::Product.new(code: "G01", price: "24.95")
    @offer = Acme::Offers::BuyOneGetOneHalfPrice.new(product_code: "R01")
  end

  def test_no_discount_for_a_single_unit
    assert_equal BigDecimal("0"), @offer.discount([@red])
  end

  def test_halves_the_second_unit
    assert_equal BigDecimal("16.475"), @offer.discount([@red, @red])
  end

  def test_discounts_once_per_pair
    assert_equal BigDecimal("16.475"), @offer.discount([@red, @red, @red])
    assert_equal BigDecimal("32.95"), @offer.discount([@red, @red, @red, @red])
  end

  def test_ignores_other_products
    assert_equal BigDecimal("0"), @offer.discount([@green, @green])
  end
end
