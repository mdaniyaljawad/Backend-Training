# Ruby: Enumerable Price Report, Car, Priceable, Garage and NotForSale

Environment: Ruby 2.6.10 (system Ruby), no gems. Files are in this folder; the screenshots are in [screenshots/](screenshots/).
No `cars.json` was supplied, so [generate_cars.rb](generate_cars.rb) writes a deterministic one ([cars.json](cars.json), 51 cars).
To use the real file, run `ruby price_report.rb path/to/cars.json`.

## 1. Price report ([price_report.rb](price_report.rb))

Reads `cars.json`, prints the average price per make and the makes with more than ten cars. Only Enumerable methods are used (`group_by`, `map`, `select`, `sum`, `sort_by`); there are no hand-written loops or counters.

```ruby
by_make = cars.group_by { |c| c['make'] }

averages = by_make.map { |make, list| [make, list.sum { |c| c['price'] } / list.size.to_f] }
                  .sort_by { |make, _| make }

big_makes = by_make.select { |_, list| list.size > 10 }
                   .map { |make, list| [make, list.size] }
                   .sort_by { |make, n| [-n, make] }
```

![price_report.rb output](screenshots/01-price-report.png)

| Make   | Cars | Average price | More than ten? |
|--------|-----:|--------------:|:--------------:|
| Toyota | 14   | 21750.00      | yes |
| Honda  | 12   | 20250.00      | yes |
| Nissan | 11   | 18000.00      | yes |
| BMW    | 10   | 34750.00      | no (exactly ten) |
| Kia    | 4    | 15250.00      | no |

The BMW row is deliberate: the cutoff is `> 10`, so exactly ten must not appear. Raw output: [price_report_output.txt](price_report_output.txt).

## 2. Car, Priceable, Garage, NotForSale ([garage.rb](garage.rb))

| Piece | What it does |
|-------|--------------|
| `NotForSale < StandardError` | Carries the refused `car` and builds the message `"<name> is not for sale"`. |
| `Priceable#discounted_price(percent = 10)` | Price with `percent` taken off, rounded to cents; raises `ArgumentError` outside 0..100. |
| `Car` | Includes `Priceable`. `sell!(percent)` raises `NotForSale` unless `for_sale?`, else returns the discounted price. |
| `Garage` | `each` yields every car to the caller's block (an Enumerator without a block). Also `include Enumerable`, so `map`, `select` and the rest come for free. |

The caller owns the rescue:

```ruby
garage.each do |car|
  begin
    puts format('%-22s list %9.2f  after 10%% off %9.2f', car.name, car.price, car.sell!(10))
  rescue NotForSale => e
    puts "skipped: #{e.message}"
  end
end
```

![garage.rb output](screenshots/02-garage-not-for-sale.png)

The two `skipped:` lines are `NotForSale` being raised and rescued. One is a car from `cars.json` with `for_sale: false`, the other is the 1975 Ford Pinto added by hand. Raw output: [garage_output.txt](garage_output.txt).

## 3. Notes

- Ruby 2.6 has no `tally` or `filter_map`, so the report sticks to methods that exist in 2.6.
- Day 5 turns this code into a gem-style project with specs: [../Day-5/](../Day-5/Ruby-Project-RSpec-RuboCop-Debugger.md).
