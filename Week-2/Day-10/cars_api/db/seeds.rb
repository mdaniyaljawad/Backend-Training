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
    car.make        = MAKES[(i / 3) % MAKES.size]
    car.year        = 2015 + (i % 11)
    car.price_cents = 1_000_000 + i * 50_000
  end
end

Car.order(:id).each do |car|
  car.update!(sold_at: Time.utc(2026, 11, 1 + car.id % 28)) if car.id % 5 == 0 && car.sold_at.nil?

  next unless car.id <= 20

  Inspection.find_or_create_by!(car: car, inspected_on: Date.new(2026, 10, 1)) do |i|
    i.result = car.id % 4 == 0 ? "failed" : "passed"
  end
  Inspection.find_or_create_by!(car: car, inspected_on: Date.new(2026, 11, 1)) do |i|
    i.result = "passed"
    i.notes  = "Re-inspected"
  end
end

puts "Seeded #{Dealer.count} dealers, #{Car.count} cars (#{Car.available.count} available) and #{Inspection.count} inspections"
