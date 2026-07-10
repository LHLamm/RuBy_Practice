# frozen_string_literal: true

class TaxCalculator
  def calculate(items)
    items.sum do |item|
      item[:price] * item[:qty] * tax_rate(item[:type])
    end
  end

  private

  def tax_rate(type)
    case type
    when :electronics then 0.10
    when :book        then 0.05
    else                   0
    end
  end
end
