# Week 2, Lesson 7: Routing and controllers

A JSON API for cars with full CRUD, built on the Day 6 app. The app is in [cars_api/](cars_api/). The `curl` calls are in [curl_all.sh](curl_all.sh) and their output is in [curl_output.txt](curl_output.txt).

## 1. What I built

| File | What it does |
|------|--------------|
| [config/routes.rb](cars_api/config/routes.rb) | `namespace :api` then `namespace :v1` then `resources :cars`. This gives five routes under `/api/v1/cars`. |
| [app/models/car.rb](cars_api/app/models/car.rb) | Validations: `make` and `model` present, `year` an integer from 1901 to next year, `price_cents` an integer of at least 0. |
| [db/migrate/..._create_cars.rb](cars_api/db/migrate/20261221092551_create_cars.rb) | The `cars` table: `make`, `model`, `year`, `price_cents`, all `NOT NULL`. |
| [app/controllers/api_controller.rb](cars_api/app/controllers/api_controller.rb) | Base controller with `rescue_from` and the one error format. |
| [app/controllers/api/v1/cars_controller.rb](cars_api/app/controllers/api/v1/cars_controller.rb) | The five actions, `before_action :set_car` and strong parameters. |

The same name appears in three places, and all three must match: the URL `/api/v1/cars`, the folder `app/controllers/api/v1/`, and the class `Api::V1::CarsController`.

## 2. The routes

`bin/rails routes -g cars`:

| Verb | URL | Action |
|------|-----|--------|
| GET | `/api/v1/cars` | `index` |
| POST | `/api/v1/cars` | `create` |
| GET | `/api/v1/cars/:id` | `show` |
| PATCH / PUT | `/api/v1/cars/:id` | `update` |
| DELETE | `/api/v1/cars/:id` | `destroy` |

`new` and `edit` are not there. They only show HTML forms, which an API has none of. I wrote `only: %i[index show create update destroy]` so the routes match the actions that exist.

## 3. The three pieces you asked for

**Strong parameters.**
```ruby
def car_params
  params.expect(car: [:make, :model, :year, :price_cents])
end
```
Only these four fields can reach the model. Anything else a client sends is dropped.

**`before_action` that loads the car.**
```ruby
before_action :set_car, only: %i[show update destroy]

def set_car
  @car = Car.find(params[:id])
end
```
`show`, `update` and `destroy` all need the same car, so it is loaded once. `Car.find` raises `RecordNotFound` if the id does not exist, so those three actions never run for a missing car.

**One error format, defined in one place.** `ApiController` rescues three errors and renders each one in the same shape:

```json
{"error": {"code": "...", "message": "...", "details": {}}}
```

| Error | Status | `code` |
|-------|--------|--------|
| `ActiveRecord::RecordNotFound` | 404 | `not_found` |
| `ActiveRecord::RecordInvalid` | 422 | `validation_failed` (field errors go in `details`) |
| `ActionController::ParameterMissing` | 400 | `bad_request` |

The actions contain no error handling. `create!`, `update!` and `find` raise, and `rescue_from` turns the exception into the response. That is why each action is two or three lines.

## 4. Trying every action with curl

All of these ran against the real server ([curl_output.txt](curl_output.txt) has the full output):

| Call | Result |
|------|--------|
| `GET /api/v1/cars` (empty table) | 200 `[]` |
| `POST` with `{"car": {...}}` | 201, the new car with its `id` |
| `POST` with a flat body `{"make": ...}` | 201 as well. Rails wraps a JSON body under `car` for you (parameter wrapping). |
| `GET /api/v1/cars` | 200, both cars |
| `GET /api/v1/cars/1` | 200, one car |
| `PATCH /api/v1/cars/1` with a new price | 200, the updated car |
| `DELETE /api/v1/cars/2` | 204, empty body |
| `GET /api/v1/cars/2` (deleted) | 404 `not_found`, "Car not found" |
| `POST` with empty make, year 1800, negative price | 422 `validation_failed`, with `details` for `make`, `year` and `price_cents` |
| `PATCH` with `year: "abc"` | 422, `year: ["is not a number"]` |
| `POST` with `{}` | 400 `bad_request`, "param is missing ... car" |
| `POST` with extra `id: 99` and `admin: true` | 201, but the car got `id` 3, not 99. The extra fields were dropped. |
| `DELETE /api/v1/cars/999` | 404 `not_found` |

Every error has the same top-level `error` key, so a frontend needs only one function to handle them.

## 5. Things worth knowing

- **Status codes carry the meaning.** Success returns 200, 201 or 204. Missing records return 404, invalid data returns 422 and a malformed request returns 400. The error body is never sent with a 200.
- **`create!`, `update!` and `destroy!` use the bang versions on purpose.** They raise on failure, and `rescue_from` handles the result. The plain `save` returns `false` and silently continues.
- **The model returns every column.** `render json: car` sends everything, including `created_at` and `updated_at`. That is fine for practice. Lesson 10 adds serializers so you choose which fields go out.
- **Prices are stored in cents** (`price_cents`, an integer), not as a float, to avoid rounding errors.
- **Day 7 has its own databases** (`cars_api_d7_development` and `cars_api_d7_test`), so it does not touch Day 6's data.
