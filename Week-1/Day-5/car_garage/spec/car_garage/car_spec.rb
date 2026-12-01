# frozen_string_literal: true

RSpec.describe CarGarage::Car do
  subject(:car) { described_class.new(make: 'Toyota', model: 'Corolla', year: 2020, price: 20_000) }

  it 'builds a readable name' do
    expect(car.name).to eq('2020 Toyota Corolla')
  end

  it 'is for sale by default' do
    expect(car).to be_for_sale
  end

  it 'can be built from a cars.json hash' do
    hash = { 'make' => 'Kia', 'model' => 'Rio', 'year' => 2019, 'price' => 9000, 'for_sale' => false }

    expect(described_class.from_hash(hash)).not_to be_for_sale
  end

  describe '#discounted_price (Priceable)' do
    it 'takes the percentage off the price' do
      expect(car.discounted_price(25)).to eq(15_000.0)
    end

    it 'defaults to 10 percent' do
      expect(car.discounted_price).to eq(18_000.0)
    end

    it 'rejects a percentage outside 0..100' do
      expect { car.discounted_price(150) }.to raise_error(ArgumentError, /between 0 and 100/)
    end
  end

  describe '#sell!' do
    it 'returns the discounted price for a car that is for sale' do
      expect(car.sell!(10)).to eq(18_000.0)
    end

    it 'raises NotForSale for a car that is not for sale' do
      pinto = described_class.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)

      expect { pinto.sell!(10) }.to raise_error(CarGarage::NotForSale, '1975 Ford Pinto is not for sale')
    end

    it 'gives the rescuer the car that was refused' do
      pinto = described_class.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)
      refused = begin
        pinto.sell!
      rescue CarGarage::NotForSale => e
        e.car
      end

      expect(refused).to be(pinto)
    end
  end
end
