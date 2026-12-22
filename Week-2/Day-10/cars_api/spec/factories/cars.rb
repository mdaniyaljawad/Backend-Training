FactoryBot.define do
  factory :car do
    dealer
    make        { "Toyota" }
    year        { 2021 }
    price_cents { 1_850_000 }
    sequence(:vin) { |n| "VIN#{n.to_s.rjust(14, '0')}" }

    trait :sold do
      sold_at { 1.day.ago }
    end
  end
end
