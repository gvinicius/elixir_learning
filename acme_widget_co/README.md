# Acme Widget Co — Basket

A proof of concept for Acme Widget Co's sales system: a basket that prices
products, applies special offers, and adds delivery according to how much was
spent.

## Running it

```
cd acme_widget_co
rake              # run the tests (29 examples, minitest, no gems needed)
bin/basket R01 R01
# => Total: $54.37
```

## How it works

`Basket` is handed three collaborators and coordinates them. It owns no pricing
policy itself:

```ruby
Acme::Basket.new(
  catalogue:      Acme::Catalogue.new([...]),                 # #fetch(code) -> Product
  delivery_rules: Acme::Delivery::Tiered.new(0 => "4.95"),    # #charge_for(subtotal) -> amount
  offers:         [Acme::Offers::BuyOneGetOneHalfPrice.new(product_code: "R01")]
)                                                             # #discount(products) -> amount
```

A total is computed in three steps:

1. sum the price of everything added,
2. subtract what each offer reports as its discount,
3. ask the delivery rules what that discounted subtotal costs to ship.

| Class | Responsibility |
| --- | --- |
| `Product` | Immutable code + price |
| `Catalogue` | Look a product up by code; raise on unknown codes |
| `Delivery::Tiered` | Delivery charge for a subtotal, from configured tiers |
| `Offers::BuyOneGetOneHalfPrice` | Discount for "buy one, get the second half price" |
| `Basket` | Add products; combine goods, offers and delivery into a total |
| `Store` | The only place that knows Acme's real catalogue, tiers and offers |

### Extending it

Both variable parts are strategies, injected as plain objects with one method
each — the interfaces are one method wide so a replacement is easy to write and
easy to fake in a test.

**A new offer** is any object with `#discount(products)`. To add "three greens
for the price of two", write the class and add it to `Store#offers`; nothing
else changes. Offers report an amount rather than mutating the basket, so they
compose and stay unaware of each other and of delivery.

**Different delivery rules** are any object with `#charge_for(subtotal)`.
`Tiered` already covers "cheaper as you spend more" through configuration —
`Tiered.new(0 => "4.95", 50 => "2.95", 90 => "0")` — so new thresholds are data,
not code. Flat-rate or weight-based delivery would be a new class implementing
the same method.

## Assumptions

- **Delivery is charged on the discounted subtotal.** Offers are applied first,
  so `R01, R01` ($65.90 → $49.42 after the offer) pays the $4.95 tier rather
  than the $2.95 one. This matches the expected total of $54.37.
- **Fractions of a cent are truncated, not rounded.** Half-price offers produce
  them: `R01, R01` is exactly $54.375 and the brief expects **$54.37**, and
  `B01, B01, R01, R01, R01` is $98.275 expecting **$98.27**. Rounding half up
  would give $54.38 and $98.28, so the customer is never charged for a partial
  cent.
- **The delivery tiers are inclusive at the bottom.** "Orders under $50 cost
  $4.95, under $90 cost $2.95, $90 or more are free", so exactly $50 pays $2.95
  and exactly $90 ships free.
- **"Buy one, get the second half price" repeats per pair.** Four reds discount
  two halves, three reds discount one; the brief's third example (three reds)
  confirms this.
- **An empty basket totals $0.00** rather than paying the bottom delivery tier.
- **Money is `BigDecimal` throughout.** Prices are constructed from strings so
  no value ever passes through a binary float.
- **Unknown product codes raise** `Catalogue::UnknownProduct` when added, so a
  typo fails at the point of the mistake instead of skewing a total.

## Tests

`rake` runs everything. Each class is tested on its own; `test/basket_test.rb`
additionally covers the four baskets from the brief:

| Products | Expected | |
| --- | --- | --- |
| B01, G01 | $37.85 | ✅ |
| R01, R01 | $54.37 | ✅ |
| R01, G01 | $60.85 | ✅ |
| B01, B01, R01, R01, R01 | $98.27 | ✅ |

Beyond those: an empty basket, delivery tier boundaries, a basket with no
offers at all, insensitivity to the order things are added in, and the case
where an offer pushes an order into a *higher* delivery tier.

## What I would do next

- A `Money` type, if prices ever needed formatting or currency; `BigDecimal`
  plus truncation at the boundary is enough for this scope.
- Offers that need to see the whole basket (mix-and-match across products) would
  keep the same `#discount(products)` interface, but ordering between competing
  offers would need a rule — out of scope while there is one offer.
- Quantities on `add` (`add("R01", 3)`) once a UI exists; the brief's interface
  takes a single code.
