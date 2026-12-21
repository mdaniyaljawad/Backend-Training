# Week 2, Lesson 8: Active Record: migrations, models and validations

Dealers and cars with migrations, validations and 50 seeded cars. The app is in [cars_api/](cars_api/). The outputs are [migration_output.txt](migration_output.txt), [seed_output.txt](seed_output.txt) and [console_output.txt](console_output.txt).

## 1. What I built

| File | What it does |
|------|--------------|
| [db/migrate/..._create_dealers.rb](cars_api/db/migrate/20261221124552_create_dealers.rb) | `dealers`: `name` and `city`, both `NOT NULL`, plus a unique index on `name`. |
| [db/migrate/..._create_cars.rb](cars_api/db/migrate/20261221124553_create_cars.rb) | `cars`: a `dealer` reference (`NOT NULL`, foreign key, index), `make`, `year`, `price_cents` (default 0, all `NOT NULL`), `vin` with a unique index. |
| [app/models/dealer.rb](cars_api/app/models/dealer.rb) | `has_many :cars`, validations on `name` and `city`. |
| [app/models/car.rb](cars_api/app/models/car.rb) | `belongs_to :dealer`, validations, and one callback that cleans the VIN. |
| [db/seeds.rb](cars_api/db/seeds.rb) | 3 dealers and 50 cars, safe to run again. |
| [db/schema.rb](cars_api/db/schema.rb) | Written by Rails after the migration. I did not edit it. |

## 2. Migrations

The generator creates the files, then I added `null: false`, the index and the foreign key before running them, as the lesson says.

```ruby
create_table :cars do |t|
  t.references :dealer, null: false, foreign_key: true   # dealer_id + index + foreign key
  t.string  :make,        null: false
  t.integer :year,        null: false
  t.integer :price_cents, null: false, default: 0
  t.string  :vin
  t.timestamps
end
add_index :cars, :vin, unique: true
```

I ran `db:migrate`, then `db:rollback`, then `db:migrate` again ([migration_output.txt](migration_output.txt)). The rollback removed the index and dropped the table by itself, so the migration is reversible. The lesson recommends this check before pushing any migration.

## 3. Validations and the callback

```ruby
belongs_to :dealer                                   # also validates that the dealer exists
validates :make, presence: true
validates :year, numericality: { only_integer: true, in: 1950..2030 }
validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
validates :vin, uniqueness: true, allow_nil: true
before_validation :normalise_vin                      # strip spaces and upcase
```

Each rule is paired with a database rule, so a bad row cannot get in by any route:

| Validation | Database constraint |
|------------|---------------------|
| `make` presence | `NOT NULL` |
| `belongs_to :dealer` | `NOT NULL` and a foreign key |
| `vin` uniqueness | unique index |
| `dealer.name` uniqueness | unique index |

The only callback is `before_validation`, which cleans the VIN. It only changes the record's own field, which is one of the lesson's "good uses". `Dealer has_many :cars, dependent: :restrict_with_error` means a dealer with cars cannot be destroyed.

## 4. Seeds

`bin/rails db:seed` creates 3 dealers and 50 cars. The cars rotate through dealers and makes, so the data is the same every time. It uses `find_or_create_by!`, so running it twice does not create duplicates. I ran it twice and got "3 dealers and 50 cars" both times ([seed_output.txt](seed_output.txt)).

## 5. Every query from the reading, in the console

[console_session.rb](console_session.rb) holds the expressions and [console_output.txt](console_output.txt) holds the results. I ran them through [console_runner.rb](console_runner.rb), which prints each line like `irb`, shows the result or the error, and rolls everything back at the end. The data afterwards is still 3 dealers and 50 cars. To try them yourself, run `bin/rails console --sandbox` and paste the lines.

What each method returns when things don't go to plan (from the output):

| Call | Result |
|------|--------|
| `Car.find(999_999)` | raises `ActiveRecord::RecordNotFound` |
| `Car.find_by(vin: "NOPE")` | `nil` |
| `Car.where(make: "Zzz")` | an empty relation, `#<ActiveRecord::Relation []>` |
| `Car.where(make: "Zzz").first` | `nil` |
| `car.update(year: nil)` | `false`, and `errors.full_messages` says "Year is not a number" |
| `car.update!(year: nil)` | raises `ActiveRecord::RecordInvalid` |
| `Car.create(year: nil).persisted?` | `false`, nothing saved |
| `Car.create!` with a taken VIN | raises `RecordInvalid`: "Vin has already been taken" |
| `Car.where(...).order(...)` | a relation, not an array. `.to_sql` shows the SQL it will run. |

The VIN `" jt2bf22k1w0123456 "` was saved as `"JT2BF22K1W0123456"` because of the callback.

**The database constraints, when the validations are bypassed:**

| Call | Result |
|------|--------|
| `Car.insert_all!` with a duplicate VIN | `RecordNotUnique` (unique index) |
| `Car.insert_all!` with `make: nil` | `NotNullViolation` |
| `Car.insert_all!` with `dealer_id: 999_999` | `InvalidForeignKey` |
| `Dealer.first.destroy` | `false`, "Cannot delete record because dependent cars exist" |

Plain `insert_all` with the same duplicate VIN did not raise. It skipped the row quietly and returned no rows. The index still protected the data, but you would not know unless you checked. Use `insert_all!` if you want an error.

`destroy` and `delete` both removed the car (the count went from 51 to 50 to 49). The difference is that `destroy` runs callbacks and `dependent:` rules first and `delete` goes straight to SQL. This app has no `before_destroy` callback, so you cannot see the difference here.
