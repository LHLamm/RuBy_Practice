# frozen_string_literal: true

require 'discount_validator'

RSpec.describe DiscountValidator do
  subject(:validator) { described_class.new }

  describe '#calculate' do
    context 'with SAVE10 coupon' do
      it 'returns 10% of subtotal' do
        # 1000 * 0.10 = 100.0
        expect(validator.calculate(1000, 'SAVE10')).to eq(100.0)
      end
    end

    context 'with SAVE20 coupon' do
      it 'returns 20% of subtotal' do
        # 1000 * 0.20 = 200.0
        expect(validator.calculate(1000, 'SAVE20')).to eq(200.0)
      end
    end

    context 'with an unrecognised coupon' do
      it 'returns 0 (no discount)' do
        expect(validator.calculate(1000, 'FLASH50')).to eq(0)
      end
    end

    context 'with nil coupon' do
      it 'returns 0 (no discount)' do
        expect(validator.calculate(1000, nil)).to eq(0)
      end
    end

    context 'when subtotal is 0' do
      it 'returns 0 regardless of coupon code' do
        expect(validator.calculate(0, 'SAVE20')).to eq(0)
      end
    end

    context 'with a non-round subtotal' do
      it 'applies the discount precisely' do
        # 150 * 0.10 = 15.0
        expect(validator.calculate(150, 'SAVE10')).to eq(15.0)
      end
    end
  end
end
