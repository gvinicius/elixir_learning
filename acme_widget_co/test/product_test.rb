require_relative "test_helper"

class ProductTest < Minitest::Test
  def test_normalises_the_code_and_keeps_the_price_exact
    product = Acme::Product.new(code: "r01", price: "32.95")

    assert_equal "R01", product.code
    assert_equal BigDecimal("32.95"), product.price
  end

  def test_accepts_a_numeric_price_without_floating_point_drift
    assert_equal BigDecimal("0.1"), Acme::Product.new(code: "X01", price: 0.1).price
  end

  def test_products_with_the_same_code_and_price_are_equal
    assert_equal Acme::Product.new(code: "R01", price: "32.95"),
                 Acme::Product.new(code: "R01", price: "32.95")
  end

  def test_is_frozen
    assert_predicate Acme::Product.new(code: "R01", price: "32.95"), :frozen?
  end
end
