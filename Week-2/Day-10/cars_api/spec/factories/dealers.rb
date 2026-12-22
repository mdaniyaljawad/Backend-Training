FactoryBot.define do
  factory :dealer do
    sequence(:name) { |n| "Dealer #{n}" }
    city { "Dubai" }
  end
end
