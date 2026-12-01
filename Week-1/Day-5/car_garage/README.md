# car_garage

Lessons 3–4 code (Enumerable price report, `Car`, `Priceable`, `Garage`, `NotForSale`) as a small Ruby project.

```
.ruby-version   3.4.6          Gemfile / Gemfile.lock
.rubocop.yml    RuboCop + rubocop-rspec
lib/car_garage/ not_for_sale, priceable, car, garage, price_report
spec/           17 passing examples + 1 deliberately failing debugger demo
bin/report      prints the Lesson 3 report from data/cars.json
```

## Setup and commands

```sh
bundle install
bundle exec rspec                     # 17 examples, 0 failures (the debugger demo is excluded)
bundle exec rubocop                   # no offenses
bin/report                            # average price per make, makes with > 10 cars
```

The NotForSale example is `spec/car_garage/car_spec.rb` ("raises NotForSale for a car that is not for sale").

## Debugging a failing example with binding.break

[spec/car_garage/car_debug_spec.rb](spec/car_garage/car_debug_spec.rb) builds a not-for-sale Pinto, stops on
`binding.break`, then calls `car.sell!`, which raises `NotForSale` and fails the example.
Run it with `bundle exec rspec --tag debug_demo` and type commands at the `(rdbg)` prompt:

```
p car              => #<CarGarage::Car ... @for_sale=false, @make="Ford", @model="Pinto", @price=3000, @year=1975>
car.for_sale?      => false
car.price          => 3000
car.name           => "1975 Ford Pinto"
info locals        => %self = #<RSpec::ExampleGroups::CarGarageCar_2 ...>, car = #<CarGarage::Car ...>
continue
```

Inspecting the car shows `for_sale=false`, which explains the failure: the example's expectation is wrong, not
`sell!`. The recorded session is in [debugger_session.txt](debugger_session.txt) (it was driven by piping
the commands to stdin).

Note: if stdin is closed (for example `< /dev/null`) the debugger sees end-of-input, treats it as "quit" and the
run ends with `1 example, 0 failures`; type `continue` (or pipe it) to let the example run on and fail.
