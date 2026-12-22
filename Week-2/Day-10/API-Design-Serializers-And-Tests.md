# Week 2, Lesson 10: API design, serializers and tests

Cars serialized with their dealer, a paginated index with page metadata, and request specs for index, show and create (including a 422). The app is in [cars_api/](cars_api/). The outputs are [rspec_output.txt](rspec_output.txt) and [curl_output.txt](curl_output.txt).

## 1. What I built

| File                                                                                            | What it does                                                                          |
| ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| [app/serializers/car_serializer.rb](cars_api/app/serializers/car_serializer.rb)                 | Lists the fields a car sends out and nests its dealer.                                |
| [app/serializers/dealer_serializer.rb](cars_api/app/serializers/dealer_serializer.rb)           | `id`, `name`, `city`.                                                                 |
| [app/controllers/api/v1/cars_controller.rb](cars_api/app/controllers/api/v1/cars_controller.rb) | `index` (filters and pagination), `show` and `create`.                                |
| [config/routes.rb](cars_api/config/routes.rb)                                                   | `/api/v1/cars` (index, show, create) and the Day 9 `/api/v1/dealers/:dealer_id/cars`. |
| [spec/requests/api/v1/cars_spec.rb](cars_api/spec/requests/api/v1/cars_spec.rb)                 | 18 request specs.                                                                     |
| [spec/factories/](cars_api/spec/factories/)                                                     | FactoryBot factories for dealers and cars, with a `:sold` trait.                      |

I added three gems: `alba` (serializer, the one the lesson shows), `rspec-rails` and `factory_bot_rails`. I wrote the pagination by hand, as the lesson's code does. A real project would use its pagination gem, such as Pagy.

## 2. The serializer

```ruby
class CarSerializer
  include Alba::Resource
  attributes :id, :make, :year, :price_cents, :vin, :sold_at
  one :dealer, resource: DealerSerializer
end
```

Only the listed fields go out. `created_at` and `updated_at` do not, and a column added to the table later will not leak by accident. A spec checks the exact keys. The controller calls `includes(:dealer)`, so the dealers load in one query instead of one per car (an N+1). A spec counts the dealer queries to check that.

## 3. Pagination

`GET /api/v1/cars?page=2&per_page=10`:

```json
{ "data": [ ...cars with their dealer... ],
  "meta": { "page": 2, "per_page": 10, "total_count": 40, "total_pages": 4 } }
```

- `per_page` defaults to 25 and is capped at 100. `?per_page=1000` returns `per_page: 100`.
- The list is ordered by `price_cents, id`. An unordered list can show the same row on two pages.
- It uses offset pagination (`page` and `per_page`), which allows jumping to any page and gives a total. The lesson notes that rows can repeat or vanish if cars are added between two requests. Cursor pagination avoids that.
- The index leaves out sold cars, as the Day 9 endpoint did. It keeps the `make` and `max_price_cents` filters, and the dealer-scoped route still works.

Results on the seeded data (40 available cars, [curl_output.txt](curl_output.txt)):

| Request                                                 | Result                                              |
| ------------------------------------------------------- | --------------------------------------------------- |
| `/cars`                                                 | 25 cars, `total_pages: 2`                           |
| `/cars?page=2`                                          | 15 cars                                             |
| `/cars?per_page=10&page=4`                              | 10 cars                                             |
| `/cars?per_page=1000`                                   | `per_page: 100`, all 40 cars                        |
| `/cars?make=Kia&max_price_cents=2000000`                | 4 cars                                              |
| `/dealers/2/cars?per_page=5`                            | 5 cars, `total_count: 13`, `total_pages: 3`         |
| `/cars/1`                                               | 200, the car with its dealer                        |
| `/cars/0`                                               | 404 in the standard error format                    |
| `POST` a valid car                                      | 201 with the new car and its dealer                 |
| `POST` with `make: ""`, `year: 1800`, `price_cents: -5` | 422, `details` for `make`, `year` and `price_cents` |
| `POST` with `dealer_id: 0`                              | 422, `details: {"dealer": ["must exist"]}`          |
| `POST` with `{}`                                        | 400 `bad_request`                                   |

## 4. The request specs

`bundle exec rspec`: **18 examples, 0 failures** ([rspec_output.txt](rspec_output.txt)). Each spec sends a real HTTP request through routing, controller, model, database and serializer.

| Endpoint                | Specs                                                                                                                                                                                             |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `GET /cars`             | cars with their dealer and the meta, exact serializer keys, `page` and `per_page`, the cap at 100, sold cars left out, `make` and price filters, one dealer query for 5 cars, 400 for a bad price |
| `GET /dealers/:id/cars` | only that dealer's cars, 404 for an unknown dealer                                                                                                                                                |
| `GET /cars/:id`         | the car with its dealer, 404 in the standard error format                                                                                                                                         |
| `POST /cars`            | 201 and the JSON, unpermitted fields ignored, **422 with field errors**, 422 for an unknown dealer, nothing saved when invalid, 400 when `car` is missing                                         |

The lesson also lists access failures (401, 403). This app has no authentication yet, so there is nothing to test there.
