# frozen_string_literal: true

RSpec.describe CarGarage::PriceReport do
  let(:cars) do
    [{ 'make' => 'A', 'price' => 100 }, { 'make' => 'A', 'price' => 200 }, { 'make' => 'B', 'price' => 50 }]
  end

  it 'averages the price per make' do
    expect(described_class.new(cars).average_price_per_make).to eq('A' => 150.0, 'B' => 50.0)
  end

  it 'lists makes with strictly more than the limit' do
    expect(described_class.new(cars).makes_with_more_than(1)).to eq(['A'])
  end

  it 'does not count a make that has exactly the limit' do
    expect(described_class.new(cars).makes_with_more_than(2)).to be_empty
  end

  it 'reads the shipped cars.json' do
    report = described_class.from_file(File.join(__dir__, '..', '..', 'data', 'cars.json'))

    expect(report.makes_with_more_than(10)).to contain_exactly('Toyota', 'Honda', 'Nissan')
  end
end
