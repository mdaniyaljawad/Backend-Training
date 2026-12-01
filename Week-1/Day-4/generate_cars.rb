# Builds a deterministic cars.json (no cars.json was provided).
# Toyota 14, Honda 12 and Nissan 11 cars are over ten; BMW 10 is exactly ten; Kia 4 is under.
require 'json'

counts = { 'Toyota' => 14, 'Honda' => 12, 'Nissan' => 11, 'BMW' => 10, 'Kia' => 4 }
base   = { 'Toyota' => 18_000, 'Honda' => 17_000, 'Nissan' => 15_000, 'BMW' => 32_000, 'Kia' => 14_000 }

cars = counts.flat_map do |make, n|
  (1..n).map do |i|
    { 'id' => "#{make[0, 3].upcase}-#{i}", 'make' => make, 'model' => "M#{i}",
      'year' => 2012 + (i % 12), 'price' => base[make] + i * 500, 'for_sale' => i % 7 != 0 }
  end
end

File.write(File.join(__dir__, 'cars.json'), JSON.pretty_generate(cars) + "\n")
puts "wrote #{cars.size} cars"
