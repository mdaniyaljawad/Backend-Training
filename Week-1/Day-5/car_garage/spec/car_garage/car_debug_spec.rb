# frozen_string_literal: true

# Deliberately failing example for the debugger exercise. Excluded from a normal run; run with:
#   bundle exec rspec --tag debug_demo
RSpec.describe CarGarage::Car, :debug_demo do
  it 'sells a 1975 Ford Pinto at 10 percent off (it should NOT be for sale)' do
    car = described_class.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)

    binding.break # rubocop:disable Lint/Debugger

    expect(car.sell!(10)).to eq(2700.0)
  end
end
