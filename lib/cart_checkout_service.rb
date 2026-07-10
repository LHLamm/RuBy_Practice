# frozen_string_literal: true

require_relative 'tax_calculator'
require_relative 'discount_validator'

class CartCheckoutService
  def call(items, coupon)
    subtotal        = calculate_subtotal(items)
    tax             = TaxCalculator.new.calculate(items)
    shipping_fee    = calculate_shipping_fee(subtotal)
    discount_amount = DiscountValidator.new.calculate(subtotal, coupon)
    total           = subtotal + tax + shipping_fee - discount_amount

    {
      subtotal: subtotal,
      tax: tax,
      shipping_fee: shipping_fee,
      discount_amount: discount_amount,
      total: total
    }
  end

  private

  def calculate_subtotal(items)
    items.sum { |item| item[:price] * item[:qty] }
  end

  def calculate_shipping_fee(subtotal)
    subtotal > 1000 ? 0 : 15
  end
end
