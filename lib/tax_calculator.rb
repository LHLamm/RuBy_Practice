# frozen_string_literal: true

class TaxCalculator
  TAX_RATES = {
    electronics: 0.10,
    book: 0.05
  }.freeze

  def calculate(items)
    raise ArgumentError, 'items must be an Array' unless items.is_a?(Array)

    items.sum { |item| calculate_item_tax(item) }
  end

  private

  def calculate_item_tax(item)
    price = item[:price]
    qty   = item[:qty]

    raise ArgumentError, "invalid price: #{price.inspect}" unless price.is_a?(Numeric) && price >= 0
    raise ArgumentError, "invalid qty: #{qty.inspect}" unless qty.is_a?(Numeric) && qty >= 0

    price * qty * TAX_RATES.fetch(item[:type], 0)
  end
end
