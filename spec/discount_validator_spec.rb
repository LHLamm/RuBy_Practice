# frozen_string_literal: true

require 'discount_validator'

RSpec.describe DiscountValidator do
  subject(:validator) { described_class.new }

  describe '#calculate' do
    # ──────────────────────────────────────────────────────────────────────
    # Coupon variations
    # ──────────────────────────────────────────────────────────────────────
    context 'with SAVE10 coupon' do
      it 'applies 10% discount on the subtotal' do
        # 1000 * 0.10 = 100
        expect(validator.calculate(1000, 'SAVE10')).to eq(100.0)
      end
    end

    context 'with SAVE20 coupon' do
      it 'applies 20% discount on the subtotal' do
        # 1000 * 0.20 = 200
        expect(validator.calculate(1000, 'SAVE20')).to eq(200.0)
      end
    end

    context 'with no coupon (nil)' do
      it 'applies zero discount' do
        expect(validator.calculate(1000, nil)).to eq(0)
      end
    end

    context 'with an invalid/unknown coupon' do
      it 'applies zero discount' do
        expect(validator.calculate(1000, 'BOGUS99')).to eq(0)
      end
    end

    context 'with an empty string coupon' do
      it 'applies zero discount' do
        expect(validator.calculate(1000, '')).to eq(0)
      end
    end

    # ──────────────────────────────────────────────────────────────────────
    # Subtotal edge cases
    # ──────────────────────────────────────────────────────────────────────
    context 'when subtotal is zero' do
      it 'returns zero discount regardless of coupon' do
        expect(validator.calculate(0, 'SAVE20')).to eq(0)
      end
    end

    context 'when subtotal has decimal values' do
      it 'calculates discount proportionally' do
        # 99.99 * 0.10 = 9.999
        expect(validator.calculate(99.99, 'SAVE10')).to be_within(0.001).of(9.999)
      end
    end

    # ──────────────────────────────────────────────────────────────────────
    # Fail-fast validation
    # ──────────────────────────────────────────────────────────────────────
    context 'when subtotal is nil' do
      it 'raises ArgumentError' do
        expect { validator.calculate(nil, 'SAVE10') }.to raise_error(ArgumentError, /invalid subtotal/)
      end
    end

    context 'when subtotal is not numeric' do
      it 'raises ArgumentError' do
        expect { validator.calculate('1000', 'SAVE10') }.to raise_error(ArgumentError, /invalid subtotal/)
      end
    end

    context 'when subtotal is negative' do
      it 'raises ArgumentError' do
        expect { validator.calculate(-100, 'SAVE10') }.to raise_error(ArgumentError, /invalid subtotal/)
      end
    end
  end
end
