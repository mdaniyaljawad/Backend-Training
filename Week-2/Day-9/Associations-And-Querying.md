# Week 2, Lesson 9: Associations and querying

Dealers have many cars, cars have many inspections, two scopes, and an endpoint `/api/v1/dealers/:id/cars` with filters. The app is in [cars_api/](cars_api/). The outputs are [setup_output.txt](setup_output.txt), [console_output.txt](console_output.txt), [curl_output.txt](curl_output.txt) and [server_log_sql.txt](server_log_sql.txt).

## 1. What I built

| File                                                                                                | What it does                                                                                                               |
| --------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| [db/migrate/...\_add_sold_at_to_cars.rb](cars_api/db/migrate/20261222072332_add_sold_at_to_cars.rb) | Adds a nullable `sold_at` to `cars`. `NULL` means the car is still for sale.                                               |
| [db/migrate/...\_create_inspections.rb](cars_api/db/migrate/20261222072333_create_inspections.rb)   | `inspections`: a `car` reference (`NOT NULL`, foreign key, index), `inspected_on` and `result` (both `NOT NULL`), `notes`. |
| [app/models/car.rb](cars_api/app/models/car.rb)                                                     | `belongs_to :dealer`, `has_many :inspections`, and the scopes `available`, `cheaper_than` and `newest_first`.              |
| [app/models/inspection.rb](cars_api/app/models/inspection.rb)                                       | `belongs_to :car`. `result` must be `passed` or `failed`.                                                                  |
| [app/controllers/api/v1/cars_controller.rb](cars_api/app/controllers/api/v1/cars_controller.rb)     | The `index` action behind the endpoint.                                                                                    |
| [app/controllers/api_controller.rb](cars_api/app/controllers/api_controller.rb)                     | The error format from Day 7: 404, 422 and 400 in one shape.                                                                |
| [config/routes.rb](cars_api/config/routes.rb)                                                       | `resources :dealers, only: [] { resources :cars, only: :index }` inside `/api/v1`.                                         |

**Associations.** The table with the foreign key gets `belongs_to`: `cars.dealer_id` makes `Car belongs_to :dealer` and `Dealer has_many :cars`. The same goes for `inspections.car_id`. Both `has_many` use `dependent: :restrict_with_error`, so a dealer with cars or a car with inspections cannot be destroyed. I chose that because inspection history should not disappear with the car.

**Scopes.**

```ruby
scope :available,    -> { where(sold_at: nil) }
scope :cheaper_than, ->(cents) { where(price_cents: ...cents) }   # price_cents < cents
scope :newest_first, -> { order(created_at: :desc) }
```

## 2. The endpoint

```ruby
def index
  dealer = Dealer.find(params[:dealer_id])          # unknown dealer: 404

  cars = dealer.cars.available
  cars = cars.where(make: params[:make]) if params[:make].present?
  cars = cars.cheaper_than(max_price_cents) if params[:max_price_cents].present?

  render json: cars.order(:price_cents, :id)
end
```

The relation is built in steps, so each filter is applied only when its parameter is present. Nothing runs until `render`, so every request sends one `Car` query (plus the dealer lookup). `max_price_cents` must be a whole number, otherwise the API answers 400.

Results ([curl_output.txt](curl_output.txt)), for dealer 1 who has 17 cars, 3 of them sold:

| Request                                | Result                                                      |
| -------------------------------------- | ----------------------------------------------------------- |
| `/dealers/1/cars`                      | 200, 14 cars. The 3 sold ones are left out.                 |
| `?make=Toyota`                         | 200, 5 cars                                                 |
| `?max_price_cents=1500000`             | 200, 3 cars, all under 1,500,000                            |
| `?make=Toyota&max_price_cents=1500000` | 200, 1 car                                                  |
| `?make=Zzz`                            | 200, `[]` (an empty list is not an error)                   |
| `/dealers/999/cars`                    | 404 `not_found`, "Dealer not found"                         |
| `?max_price_cents=abc`                 | 400 `bad_request`, "max_price_cents must be a whole number" |

## 3. The SQL each query builds

The server log shows the same SQL for each request ([server_log_sql.txt](server_log_sql.txt)). For `?make=Toyota&max_price_cents=1500000`:

```sql
SELECT "dealers".* FROM "dealers" WHERE "dealers"."id" = 1 LIMIT 1
SELECT "cars".* FROM "cars" WHERE "cars"."dealer_id" = 1 AND "cars"."sold_at" IS NULL
  AND "cars"."make" = 'Toyota' AND "cars"."price_cents" < 1500000
  ORDER BY "cars"."price_cents" ASC, "cars"."id" ASC
```

Every scope adds one condition, and `dealer.cars` supplies the `dealer_id` one. The full `to_sql` output for each query is in [console_output.txt](console_output.txt). I printed them with `to_sql` through [console_runner.rb](console_runner.rb), a small runner that prints each line from [console_session.rb](console_session.rb) like `irb` and rolls back. A few examples:

| Ruby                                               | SQL                                                            |
| -------------------------------------------------- | -------------------------------------------------------------- |
| `Car.available`                                    | `WHERE "cars"."sold_at" IS NULL`                               |
| `Car.cheaper_than(2_000_000)`                      | `WHERE "cars"."price_cents" < 2000000`                         |
| `car.inspections`                                  | `WHERE "inspections"."car_id" = 1`                             |
| `where(make: ["Kia", "Nissan"])`                   | `WHERE "cars"."make" IN ('Kia', 'Nissan')`                     |
| `where(year: 2020..2024)`                          | `WHERE "cars"."year" BETWEEN 2020 AND 2024`                    |
| `where.not(make: "Kia")`                           | `WHERE "cars"."make" != 'Kia'`                                 |
| `where(make: "Kia").or(where(year: 2024))`         | `WHERE ("cars"."make" = 'Kia' OR "cars"."year" = 2024)`        |
| `joins(:dealer).where(dealers: { city: "Dubai" })` | `INNER JOIN "dealers" ON ... WHERE "dealers"."city" = 'Dubai'` |

**Joins versus includes, from the output:**

- `joins(:dealer)` adds a SQL `JOIN` and still loads only cars.
- `Car.includes(:dealer).limit(3).to_sql` shows only `SELECT "cars".* ... LIMIT 3`. The dealers are fetched by a second query when the relation loads, which `to_sql` does not show.
- `joins(:dealer).where(dealers: {...}).includes(:dealer)` becomes one big `JOIN` that selects both tables' columns (`t0_r0`, `t1_r0`, ...). Rails switches to this itself when you filter on the included table.

**Lazy relations.** `cars = Car.available; nil`, then `cars.where(make: "Kia"); nil`: `loaded?` is still `nil` (not loaded). After `cars.to_a`, `loaded?` is `true`. The `; nil` matters, because in a real console, printing a relation runs its query to show the rows.
