# frozen_string_literal: true

require_relative 'tax_calculator'
require_relative 'discount_validator'

class CartCheckoutService
  attr_reader :tax_calculator, :discount_validator

  def initialize(tax_calculator: TaxCalculator.new, discount_validator: DiscountValidator.new)
    @tax_calculator     = tax_calculator
    @discount_validator = discount_validator
  end

  def call(items:, coupon: nil)
    subtotal        = calculate_subtotal(items)
    tax             = tax_calculator.calculate(items)
    shipping_fee    = calculate_shipping_fee(subtotal)
    discount_amount = discount_validator.calculate(subtotal, coupon)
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
