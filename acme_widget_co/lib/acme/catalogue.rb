module Acme
  # Looks products up by code. Unknown codes raise rather than resolving to nil,
  # so a typo fails at the point of the mistake instead of skewing a total.
  class Catalogue
    UnknownProduct = Class.new(ArgumentError)

    def initialize(products)
      @products = products.to_h { |product| [product.code, product] }.freeze
      freeze
    end

    def fetch(code)
      @products.fetch(code.to_s.upcase) do
        raise UnknownProduct, "unknown product code: #{code.inspect}"
      end
    end
  end
end
