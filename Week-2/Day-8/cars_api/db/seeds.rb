MAKES = %w[Toyota Kia Nissan].freeze

dealers = [
  { name: "Marina Motors", city: "Dubai" },
  { name: "Gulberg Autos", city: "Lahore" },
  { name: "Harbour Cars",  city: "Karachi" }
].map do |attrs|
  Dealer.find_or_create_by!(name: attrs[:name]) { |d| d.city = attrs[:city] }
end

50.times do |i|
  Car.find_or_create_by!(vin: format("SEEDVIN%010d", i)) do |car|
    car.dealer      = dealers[i % dealers.size]
    car.make        = MAKES[i % MAKES.size]
    car.year        = 2015 + (i % 11)
    car.price_cents = 1_000_000 + i * 50_000
  end
end

puts "Seeded #{Dealer.count} dealers and #{Car.count} cars"
