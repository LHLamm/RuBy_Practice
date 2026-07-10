# frozen_string_literal: true

class DiscountValidator
  def calculate(subtotal, coupon)
    subtotal * discount_rate(coupon)
  end

  private

  def discount_rate(coupon)
    case coupon
    when 'SAVE10' then 0.10
    when 'SAVE20' then 0.20
    else               0
    end
  end
end
