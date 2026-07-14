# frozen_string_literal: true

class DiscountValidator
  DISCOUNT_RATES = {
    'SAVE10' => 0.10,
    'SAVE20' => 0.20
  }.freeze

  def calculate(subtotal, coupon)
    raise ArgumentError, "invalid subtotal: #{subtotal.inspect}" unless subtotal.is_a?(Numeric) && subtotal >= 0

    subtotal * DISCOUNT_RATES.fetch(coupon, 0)
  end
end
