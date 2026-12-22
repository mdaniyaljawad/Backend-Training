class Car < ApplicationRecord
  belongs_to :dealer
  has_many :inspections, dependent: :restrict_with_error

  scope :available,    -> { where(sold_at: nil) }
  scope :cheaper_than, ->(cents) { where(price_cents: ...cents) }
  scope :newest_first, -> { order(created_at: :desc) }

  before_validation :normalise_vin

  validates :make, presence: true
  validates :year, numericality: { only_integer: true, in: 1950..2030 }
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :vin, uniqueness: true, allow_nil: true

  private

  def normalise_vin
    self.vin = vin.to_s.strip.upcase.presence
  end
end
