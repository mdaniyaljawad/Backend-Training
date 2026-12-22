class Inspection < ApplicationRecord
  RESULTS = %w[passed failed].freeze

  belongs_to :car

  validates :inspected_on, presence: true
  validates :result, inclusion: { in: RESULTS }
end
