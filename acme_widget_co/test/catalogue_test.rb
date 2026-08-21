require_relative "test_helper"

class CatalogueTest < Minitest::Test
  def setup
    @red = Acme::Product.new(code: "R01", price: "32.95")
    @catalogue = Acme::Catalogue.new([@red])
  end

  def test_fetches_a_product_by_code
    assert_equal @red, @catalogue.fetch("R01")
  end

  def test_fetches_case_insensitively
    assert_equal @red, @catalogue.fetch("r01")
  end

  def test_raises_for_an_unknown_code
    error = assert_raises(Acme::Catalogue::UnknownProduct) { @catalogue.fetch("Z99") }

    assert_match "Z99", error.message
  end
end
