# frozen_string_literal: true

module CarGarage
  class Car
    include Priceable

    attr_reader :make, :model, :year, :price

    def self.from_hash(hash)
      new(make: hash.fetch('make'), model: hash.fetch('model'), year: hash.fetch('year'),
          price: hash.fetch('price'), for_sale: hash.fetch('for_sale', true))
    end

    def initialize(make:, model:, year:, price:, for_sale: true)
      @make = make
      @model = model
      @year = year
      @price = price
      @for_sale = for_sale
    end

    def for_sale?
      @for_sale
    end

    def name
      "#{year} #{make} #{model}"
    end

    # Returns the discounted price, or raises NotForSale.
    def sell!(percent = 0)
      raise NotForSale, self unless for_sale?

      discounted_price(percent)
    end
  end
end
