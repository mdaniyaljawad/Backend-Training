class Dealer < ApplicationRecord
  has_many :cars, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :city, presence: true
end
