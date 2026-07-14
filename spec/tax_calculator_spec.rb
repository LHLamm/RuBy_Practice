# frozen_string_literal: true

require 'tax_calculator'

RSpec.describe TaxCalculator do
  subject(:calculator) { described_class.new }

  describe '#calculate' do
    context 'when items list is empty' do
      it 'returns 0' do
        expect(calculator.calculate([])).to eq(0)
      end
    end

    context 'when item type is :electronics' do
      let(:items) { [{ name: 'MacBook Pro', price: 1000, qty: 1, type: :electronics }] }

      it 'applies 10% tax rate' do
        # 1000 * 1 * 0.10 = 100
        expect(calculator.calculate(items)).to eq(100.0)
      end
    end

    context 'when item type is :book' do
      let(:items) { [{ name: 'Ruby Book', price: 100, qty: 2, type: :book }] }

      it 'applies 5% tax rate' do
        # 100 * 2 * 0.05 = 10
        expect(calculator.calculate(items)).to eq(10.0)
      end
    end

    context 'when item type is unknown' do
      let(:items) { [{ name: 'Mystery Item', price: 50, qty: 1, type: :food }] }

      it 'applies 0% tax (no tax on unknown types)' do
        expect(calculator.calculate(items)).to eq(0)
      end
    end

    context 'with multiple items of mixed types' do
      let(:items) do
        [
          { name: 'MacBook Pro M1', price: 1200, qty: 1, type: :electronics },
          { name: 'Ruby Book',      price: 100,  qty: 2, type: :book }
        ]
      end

      it 'sums tax across all items using Enumerable#sum' do
        # electronics: 1200 * 1 * 0.10 = 120.0
        # book:        100  * 2 * 0.05 =  10.0
        # total:                          130.0
        expect(calculator.calculate(items)).to eq(130.0)
      end
    end

    context 'when quantity is greater than 1 for electronics' do
      let(:items) { [{ name: 'iPad', price: 500, qty: 3, type: :electronics }] }

      it 'multiplies tax by quantity' do
        # 500 * 3 * 0.10 = 150.0
        expect(calculator.calculate(items)).to eq(150.0)
      end
    end

    # ──────────────────────────────────────────────────────────────────────
    # Fail-fast validation
    # ──────────────────────────────────────────────────────────────────────
    context 'when items is nil' do
      it 'raises ArgumentError' do
        expect { calculator.calculate(nil) }.to raise_error(ArgumentError, /items must be an Array/)
      end
    end

    context 'when items is not an Array' do
      it 'raises ArgumentError' do
        expect { calculator.calculate('not an array') }.to raise_error(ArgumentError, /items must be an Array/)
      end
    end

    context 'when an item is missing :price' do
      let(:items) { [{ name: 'Mouse', qty: 2, type: :electronics }] }

      it 'raises ArgumentError' do
        expect { calculator.calculate(items) }.to raise_error(ArgumentError, /invalid price/)
      end
    end

    context 'when an item is missing :qty' do
      let(:items) { [{ name: 'Mouse', price: 50, type: :electronics }] }

      it 'raises ArgumentError' do
        expect { calculator.calculate(items) }.to raise_error(ArgumentError, /invalid qty/)
      end
    end

    context 'when :price is not numeric' do
      let(:items) { [{ name: 'Mouse', price: '50', qty: 1, type: :electronics }] }

      it 'raises ArgumentError' do
        expect { calculator.calculate(items) }.to raise_error(ArgumentError, /invalid price/)
      end
    end

    context 'when :price is negative' do
      let(:items) { [{ name: 'Mouse', price: -50, qty: 1, type: :electronics }] }

      it 'raises ArgumentError' do
        expect { calculator.calculate(items) }.to raise_error(ArgumentError, /invalid price/)
      end
    end
  end
end
