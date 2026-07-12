# frozen_string_literal: true

class TaxCalculator
  TAX_RATES = {
    electronics: 0.10,
    book: 0.05
  }.freeze

  def calculate(items)
    items.sum do |item|
      item[:price] * item[:qty] * TAX_RATES.fetch(item[:type], 0)
    end
  end
end
