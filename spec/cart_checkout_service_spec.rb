# frozen_string_literal: true

require 'cart_checkout_service'

RSpec.describe CartCheckoutService do
  subject(:service) { described_class.new }

  # ──────────────────────────────────────────────────────────────────────────
  # Happy-path: mixed cart, subtotal > 1000, SAVE10 coupon
  # ──────────────────────────────────────────────────────────────────────────
  describe '#call' do
    let(:electronics) { { name: 'MacBook Pro M1', price: 1200, qty: 1, type: :electronics } }
    let(:books)       { { name: 'Ruby Book',      price: 100,  qty: 2, type: :book } }
    let(:mixed_items) { [electronics, books] }
    let(:result)      { service.call(items: mixed_items, coupon: 'SAVE10') }

    it 'calculates subtotal as price × qty summed across all items' do
      # 1200 * 1 + 100 * 2 = 1400
      expect(result[:subtotal]).to eq(1400)
    end

    it 'calculates tax via TaxCalculator' do
      # electronics: 1200 * 0.10 = 120, book: 200 * 0.05 = 10 → 130
      expect(result[:tax]).to eq(130.0)
    end

    it 'waives shipping when subtotal exceeds $1000' do
      expect(result[:shipping_fee]).to eq(0)
    end

    it 'applies SAVE10 coupon as 10% off subtotal' do
      # 1400 * 0.10 = 140
      expect(result[:discount_amount]).to eq(140.0)
    end

    it 'computes final total correctly' do
      # 1400 + 130 + 0 - 140 = 1390
      expect(result[:total]).to eq(1390.0)
    end

    it 'returns a Hash with exactly the required five keys' do
      expect(result.keys).to contain_exactly(
        :subtotal, :tax, :shipping_fee, :discount_amount, :total
      )
    end

    # ────────────────────────────────────────────────────────────────────────
    # Shipping fee boundary conditions
    # ────────────────────────────────────────────────────────────────────────
    context 'when subtotal is exactly $1000 (boundary)' do
      # Condition is `subtotal > 1000`, so exactly 1000 still pays shipping
      let(:items) { [{ name: 'Device', price: 500, qty: 2, type: :electronics }] }

      it 'charges the $15 shipping fee' do
        expect(service.call(items: items, coupon: nil)[:shipping_fee]).to eq(15)
      end
    end

    context 'when subtotal is below $1000' do
      let(:items) { [{ name: 'Ruby Book', price: 50, qty: 3, type: :book }] }
      let(:low_result) { service.call(items: items, coupon: nil) }

      it 'charges the $15 shipping fee' do
        expect(low_result[:shipping_fee]).to eq(15)
      end

      it 'adds shipping to the total' do
        # subtotal: 150 | tax: 7.5 | shipping: 15 | discount: 0 → 172.5
        expect(low_result[:total]).to eq(172.5)
      end
    end

    # ────────────────────────────────────────────────────────────────────────
    # Coupon variations
    # ────────────────────────────────────────────────────────────────────────
    context 'with SAVE20 coupon' do
      let(:result) { service.call(items: [electronics], coupon: 'SAVE20') }

      it 'applies 20% discount on the subtotal' do
        # 1200 * 0.20 = 240
        expect(result[:discount_amount]).to eq(240.0)
      end
    end

    context 'with no coupon (nil)' do
      let(:result) { service.call(items: [electronics], coupon: nil) }

      it 'applies zero discount' do
        expect(result[:discount_amount]).to eq(0)
      end
    end

    context 'with an invalid coupon' do
      let(:result) { service.call(items: [electronics], coupon: 'BOGUS99') }

      it 'applies zero discount' do
        expect(result[:discount_amount]).to eq(0)
      end
    end

    # ────────────────────────────────────────────────────────────────────────
    # Collaborator isolation via mocks (verifies SRP – delegates correctly)
    # ────────────────────────────────────────────────────────────────────────
    context 'when TaxCalculator is injected' do
      let(:fake_tax) { instance_double(TaxCalculator, calculate: 999) }
      let(:service)  { described_class.new(tax_calculator: fake_tax) }

      it 'uses the value returned by TaxCalculator#calculate' do
        expect(service.call(items: [electronics], coupon: nil)[:tax]).to eq(999)
      end
    end

    context 'when DiscountValidator is injected' do
      let(:fake_discount) { instance_double(DiscountValidator, calculate: 77) }
      let(:service) { described_class.new(discount_validator: fake_discount) }

      it 'uses the value returned by DiscountValidator#calculate' do
        expect(service.call(items: [electronics], coupon: 'SAVE10')[:discount_amount]).to eq(77)
      end
    end
  end
end
