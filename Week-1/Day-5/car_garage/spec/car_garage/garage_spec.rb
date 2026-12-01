# frozen_string_literal: true

RSpec.describe CarGarage::Garage do
  let(:corolla) { CarGarage::Car.new(make: 'Toyota', model: 'Corolla', year: 2020, price: 20_000) }
  let(:civic)   { CarGarage::Car.new(make: 'Honda', model: 'Civic', year: 2021, price: 22_000) }
  let(:garage)  { described_class.new([corolla, civic]) }

  it 'yields each car to the block' do
    expect { |probe| garage.each(&probe) }.to yield_successive_args(corolla, civic)
  end

  it 'returns an Enumerator without a block' do
    expect(garage.each).to be_a(Enumerator)
  end

  it 'gets Enumerable methods through #each' do
    expect(garage.map(&:make)).to eq(%w[Toyota Honda])
  end

  it 'lets the caller rescue NotForSale while walking the garage' do
    garage << CarGarage::Car.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)
    sold, skipped = garage.partition do |car|
      car.sell!
      true
    rescue CarGarage::NotForSale
      false
    end

    expect([sold.size, skipped.size]).to eq([2, 1])
  end
end
