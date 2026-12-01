# frozen_string_literal: true

module CarGarage
  # Expects the including class to respond to #price.
  module Priceable
    # Price after taking `percent` off, rounded to cents.
    def discounted_price(percent = 10)
      raise ArgumentError, 'percent must be between 0 and 100' unless (0..100).cover?(percent)

      (price * (100 - percent) / 100.0).round(2)
    end
  end
end
