# frozen_string_literal: true

require_relative 'lib/cart_checkout_service'

items = [
  { name: 'MacBook Pro M1', price: 1200, qty: 1, type: :electronics },
  { name: 'Ruby Book',      price: 100,  qty: 2, type: :book }
]

result = CartCheckoutService.new.call(items, 'SAVE10')
puts result
