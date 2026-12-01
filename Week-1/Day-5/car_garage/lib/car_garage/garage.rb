# frozen_string_literal: true

module CarGarage
  class Garage
    include Enumerable

    def initialize(cars = [])
      @cars = cars.dup
    end

    def <<(car)
      @cars << car
      self
    end

    # Yields each car to the block; returns an Enumerator without one.
    def each(&block)
      return enum_for(:each) unless block

      @cars.each(&block)
      self
    end
  end
end
