# Car, Priceable, Garage and NotForSale.
class NotForSale < StandardError
  attr_reader :car

  def initialize(car)
    @car = car
    super("#{car.name} is not for sale")
  end
end

module Priceable
  # percent off the list price, e.g. discounted_price(10) => 90% of price
  def discounted_price(percent = 10)
    raise ArgumentError, 'percent must be between 0 and 100' unless (0..100).cover?(percent)

    (price * (100 - percent) / 100.0).round(2)
  end
end

class Car
  include Priceable

  attr_reader :make, :model, :year, :price

  def initialize(make:, model:, year:, price:, for_sale: true)
    @make, @model, @year, @price, @for_sale = make, model, year, price, for_sale
  end

  def for_sale?
    @for_sale
  end

  def name
    "#{year} #{make} #{model}"
  end

  # Raises NotForSale unless the car can be sold; otherwise returns the discounted price.
  def sell!(percent = 0)
    raise NotForSale, self unless for_sale?

    discounted_price(percent)
  end
end

class Garage
  include Enumerable

  def initialize(cars = [])
    @cars = cars.dup
  end

  def <<(car)
    @cars << car
    self
  end

  # Yields each car to the block; without a block returns an Enumerator.
  def each(&block)
    return enum_for(:each) unless block

    @cars.each(&block)
    self
  end
end

if $PROGRAM_NAME == __FILE__
  require 'json'
  garage = Garage.new(JSON.parse(File.read(File.join(__dir__, 'cars.json'))).first(8).map do |h|
    Car.new(make: h['make'], model: h['model'], year: h['year'], price: h['price'], for_sale: h['for_sale'])
  end)
  garage << Car.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3_000, for_sale: false)

  garage.each do |car|
    begin
      puts format('%-22s list %9.2f  after 10%% off %9.2f', car.name, car.price, car.sell!(10))
    rescue NotForSale => e
      puts "skipped: #{e.message}"
    end
  end
end
