# Average price per make, and makes with more than ten cars. Enumerable methods only.
require 'json'

path = ARGV.fetch(0) { File.join(__dir__, 'cars.json') }
cars = JSON.parse(File.read(path))

by_make = cars.group_by { |c| c['make'] }

averages = by_make.map { |make, list| [make, list.sum { |c| c['price'] } / list.size.to_f] }
                  .sort_by { |make, _| make }

big_makes = by_make.select { |_, list| list.size > 10 }
                   .map { |make, list| [make, list.size] }
                   .sort_by { |make, n| [-n, make] }

puts 'Average price per make'
puts averages.map { |make, avg| format('  %-8s %10.2f', make, avg) }
puts
puts 'Makes with more than ten cars'
puts big_makes.map { |make, n| format('  %-8s %3d cars', make, n) }
