require_relative "test_helper"

class BasketTest < Minitest::Test
  CATALOGUE = Acme::Catalogue.new([
    Acme::Product.new(code: "R01", price: "32.95"),
    Acme::Product.new(code: "G01", price: "24.95"),
    Acme::Product.new(code: "B01", price: "7.95")
  ]).freeze

  DELIVERY = Acme::Delivery::Tiered.new(0 => "4.95", 50 => "2.95", 90 => "0").freeze

  OFFERS = [Acme::Offers::BuyOneGetOneHalfPrice.new(product_code: "R01")].freeze

  # The four baskets given in the brief.
  {
    %w[B01 G01] => "37.85",
    %w[R01 R01] => "54.37",
    %w[R01 G01] => "60.85",
    %w[B01 B01 R01 R01 R01] => "98.27"
  }.each do |codes, expected|
    define_method("test_#{codes.join('_').downcase}_totals_#{expected.tr('.', '_')}") do
      assert_equal BigDecimal(expected), basket(codes).total
    end
  end

  def test_an_empty_basket_costs_nothing
    assert_equal BigDecimal("0"), basket([]).total
  end

  def test_add_returns_the_basket_so_calls_chain
    subject = basket([])

    assert_same subject, subject.add("B01")
  end

  def test_delivery_is_free_once_the_top_threshold_is_reached
    # 3 x G01 = 74.85 -> 2.95 delivery; 4 x G01 = 99.80 -> free.
    assert_equal BigDecimal("77.80"), basket(%w[G01 G01 G01]).total
    assert_equal BigDecimal("99.80"), basket(%w[G01 G01 G01 G01]).total
  end

  def test_the_offer_can_drop_the_order_into_a_higher_delivery_tier
    # Two reds are 65.90 before the offer and 49.42 after, so delivery is
    # charged on the discounted subtotal: 4.95, not 2.95.
    assert_equal BigDecimal("54.37"), basket(%w[R01 R01]).total
  end

  def test_totals_are_unaffected_by_the_order_products_are_added_in
    assert_equal basket(%w[B01 R01 R01 B01 R01]).total, basket(%w[B01 B01 R01 R01 R01]).total
  end

  def test_a_basket_without_offers_pays_full_price
    subject = Acme::Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY)
    subject.add("R01").add("R01")

    assert_equal BigDecimal("68.85"), subject.total # 65.90 + 2.95 delivery
  end

  def test_an_unknown_code_is_rejected_when_added
    assert_raises(Acme::Catalogue::UnknownProduct) { basket([]).add("Z99") }
  end

  private

  def basket(codes)
    subject = Acme::Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY, offers: OFFERS)
    codes.each { |code| subject.add(code) }
    subject
  end
end
