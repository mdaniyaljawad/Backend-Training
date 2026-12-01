# frozen_string_literal: true

module CarGarage
  class NotForSale < StandardError
    attr_reader :car

    def initialize(car)
      @car = car
      super("#{car.name} is not for sale")
    end
  end
end
