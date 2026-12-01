# frozen_string_literal: true

require 'json'

module CarGarage
  # Reports over an array of car hashes (as read from cars.json). Enumerable methods only.
  class PriceReport
    def self.from_file(path)
      new(JSON.parse(File.read(path)))
    end

    def initialize(cars)
      @by_make = cars.group_by { |car| car['make'] }
    end

    # { 'Toyota' => 21750.0, ... }
    def average_price_per_make
      @by_make.transform_values { |list| list.sum { |car| car['price'] } / list.size.to_f }
    end

    # Makes with strictly more than `limit` cars.
    def makes_with_more_than(limit = 10)
      @by_make.select { |_, list| list.size > limit }.keys
    end
  end
end
