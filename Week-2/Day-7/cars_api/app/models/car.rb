class Car < ApplicationRecord
  validates :make, :model, presence: true
  validates :year, numericality: { only_integer: true, greater_than: 1900, less_than_or_equal_to: -> { Date.current.year + 1 } }
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
