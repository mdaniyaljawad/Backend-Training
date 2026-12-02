# Ruby Project: Gemfile, RuboCop, RSpec and binding.break

The Day 4 code (Enumerable report, `Car`, `Priceable`, `Garage`, `NotForSale`) as a project in [car_garage/](car_garage/).
Screenshots are in [screenshots/](screenshots/) and are rendered from the real command output of each run.

## 1. Project layout

```
car_garage/
  .ruby-version        3.4.6
  Gemfile, Gemfile.lock
  .rubocop.yml         RuboCop + rubocop-rspec
  .rspec               documentation format, loads spec_helper
  lib/car_garage.rb
  lib/car_garage/      not_for_sale.rb  priceable.rb  car.rb  garage.rb  price_report.rb
  spec/spec_helper.rb
  spec/car_garage/     car_spec.rb  garage_spec.rb  price_report_spec.rb  car_debug_spec.rb
  bin/report           prints the Day 4 report from data/cars.json
  data/cars.json
```

- **Ruby version:** the system Ruby is 2.6, which is too old for the `debug` gem behind `binding.break`. `.ruby-version` pins 3.4.6 (installed under rvm), and the Gemfile reads its `ruby` line from that file so the two cannot disagree.
- **Gems:** `rspec`, `rubocop`, `rubocop-rspec` and `debug`, installed into `vendor/bundle` (git-ignored).
- **Changes from Day 4:** the classes moved into a `CarGarage` module, `Car.from_hash` was added, and the report became a `PriceReport` class so it can be tested.

```sh
cd car_garage
bundle install
bundle exec rspec
bundle exec rubocop
```

## 2. RSpec: 17 examples, 0 failures

![rspec output](screenshots/01-rspec.png)

| Spec file | Examples | Covers |
|-----------|---------:|--------|
| `car_spec.rb` | 9 | name, default `for_sale?`, `from_hash`, `Priceable` (25%, default 10%, invalid percent), `sell!` |
| `garage_spec.rb` | 4 | yields each car, Enumerator without a block, Enumerable methods, rescuing `NotForSale` while iterating |
| `price_report_spec.rb` | 4 | averages, makes over the limit, exactly-at-limit excluded, the shipped `cars.json` |

The **NotForSale** examples are in `car_spec.rb`:

```ruby
it 'raises NotForSale for a car that is not for sale' do
  pinto = described_class.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)

  expect { pinto.sell!(10) }.to raise_error(CarGarage::NotForSale, '1975 Ford Pinto is not for sale')
end
```

A second example checks that the rescuer receives the refused car through `e.car`.

## 3. RuboCop: no offenses

![rubocop output](screenshots/02-rubocop.png)

`.rubocop.yml` enables new cops, targets Ruby 3.4, sets the line length to 110 and loads `rubocop-rspec`. One real offense turned up along the way: the debugger spec lived in `spec/debug/`, which `RSpec/SpecFilePathFormat` rejects, so it was moved to `spec/car_garage/car_debug_spec.rb`. The `binding.break` line carries `# rubocop:disable Lint/Debugger` on purpose.

## 4. Stopping inside a failing example with binding.break

[car_debug_spec.rb](car_garage/spec/car_garage/car_debug_spec.rb) is tagged `debug_demo`, so a normal `rspec` skips it. It builds a not-for-sale Pinto, stops, then calls `sell!`:

```ruby
car = described_class.new(make: 'Ford', model: 'Pinto', year: 1975, price: 3000, for_sale: false)

binding.break # rubocop:disable Lint/Debugger

expect(car.sell!(10)).to eq(2700.0)
```

Run it with `bundle exec rspec --tag debug_demo`. Execution stops at the `(rdbg)` prompt, where the car can be inspected:

![stopped at binding.break, inspecting the car](screenshots/03-binding-break-inspect-car.png)

| Command | Result |
|---------|--------|
| `p car` | `@for_sale=false, @make="Ford", @model="Pinto", @price=3000, @year=1975` |
| `car.for_sale?` | `false` |
| `car.price` | `3000` |
| `car.name` | `"1975 Ford Pinto"` |
| `info locals` | `%self` (the example) and `car` |

`for_sale?` is `false`, which already explains what follows. `continue` resumes the example:

![continue: the example fails with NotForSale](screenshots/04-failing-example-not-for-sale.png)

The failure is `CarGarage::NotForSale: 1975 Ford Pinto is not for sale`, raised at `lib/car_garage/car.rb:32`. So `sell!` is right and the example's expectation is wrong; the car should never have been sold.

Gotchas:

- The prompt was driven by piping commands to stdin (`printf 'p car\n...continue\n' | bundle exec rspec --tag debug_demo`). Run it by hand to type the commands yourself.
- If stdin is closed (`< /dev/null`) the debugger reads end-of-input as "quit" and the run ends with `1 example, 0 failures`. Type or pipe `continue` to let the example run on and fail.
- The full plain-text transcript is in [car_garage/debugger_session.txt](car_garage/debugger_session.txt).

## 5. Report script

`bin/report` prints the same numbers as Day 4 through `PriceReport`, using `data/cars.json`.
