# Week 2, Lesson 6: Rails, conventions and the request lifecycle

The practice app is in [cars_api/](cars_api/). The captured outputs are [curl_output.txt](curl_output.txt), [request_log.txt](request_log.txt), [middleware_output.txt](middleware_output.txt) and [blocked_host_output.txt](blocked_host_output.txt).

## 1. What you need to do

Run these from the `Week-2/Day-6` folder. Rails needs Ruby 3.4 here, and the Postgres container `pgtrain` must be running.

```bash
rails new cars_api --api -d postgresql    # 1. generate the app
cd cars_api
bin/rails db:create                       # 2. create the databases
bin/rails server                          # 3. start it (leave it running)
curl -i localhost:3000/health             # 4. in a second terminal: call the endpoint
```

Then look at the log (in the server terminal or `log/development.log`) and match each line to a step in section 4.

## 2. What I did

| Step                                     | What                                                                                                                                                         | Why                                                                                                                                      |
| ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `rails new cars_api --api -d postgresql` | Generated the whole app. `--api` drops the browser-only parts (views, cookies, sessions, CSRF). `-d postgresql` uses Postgres instead of the default SQLite. | You never start from an empty folder. The flags decide which pieces you get.                                                             |
| `config/database.yml`                    | Added host, port, user and password, read from environment variables, with defaults for the `pgtrain` container (port 55432).                                | The container is not on Postgres's default port. Reading `ENV` with defaults keeps secrets out of the committed file.                    |
| `bin/rails db:create`                    | Created `cars_api_development` and `cars_api_test`.                                                                                                          | Rails keeps a separate database per environment.                                                                                         |
| `config/routes.rb`                       | Added `get "health" => "health#show"`.                                                                                                                       | The routes file maps a URL to `controller#action`. This is the first place to look for any URL.                                          |
| `app/controllers/health_controller.rb`   | An action that runs `SELECT 1` and renders `{"status":"ok","database":"up"}`.                                                                                | The query is deliberate: it makes the model/database step show up in the log. Without it, `/health` would never touch a model.           |
| `.gitignore`                             | Ignores `config/master.key`, `log/`, `tmp/`, `storage/`.                                                                                                     | I generated with `--skip-git`, so Rails did not write one. The master key unlocks the encrypted credentials and must never be committed. |

Rails also ships `/up`, a built-in health check. `/health` is the one you wrote.

The convention in action: the route says `health#show`, so Rails looks for `HealthController` in `health_controller.rb` and calls its `show` method. Nothing else is wired up.

## 3. The result

`curl -i localhost:3000/health`, sent twice. Both times:

```
HTTP/1.1 200 OK
{"status":"ok","database":"up"}
```

The full responses are in [curl_output.txt](curl_output.txt).

## 4. The log, line by line

The server log for the two requests ([request_log.txt](request_log.txt)):

```
Started GET "/health" for ::1 at 2026-12-21 13:18:25 +0500
Processing by HealthController#show as */*
   (209.1ms)  SELECT 1 /*action='show',application='CarsApi',controller='health'*/
  ↳ app/controllers/health_controller.rb:3:in 'HealthController#show'
Completed 200 OK in 225ms (Views: 6.1ms | ActiveRecord: 219.3ms (1 query, 0 cached) | GC: 142.0ms)


Started GET "/health" for ::1 at 2026-12-21 13:18:34 +0500
Processing by HealthController#show as */*
   (2.9ms)  SELECT 1 /*action='show',application='CarsApi',controller='health'*/
  ↳ app/controllers/health_controller.rb:3:in 'HealthController#show'
Completed 200 OK in 5ms (Views: 0.1ms | ActiveRecord: 2.9ms (1 query, 0 cached) | GC: 0.0ms)
```

Both requests write the same five lines, so one table covers them. The numbers in brackets are the first and second request.

| Log line                                                                      | Lifecycle step          | What happened                                                                                                                                                                                                                           |
| ----------------------------------------------------------------------------- | ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| (nothing)                                                                     | 1. Puma                 | Puma accepted the connection and turned the raw HTTP into a Rack hash. It writes nothing to the Rails log.                                                                                                                              |
| `Started GET "/health" for ::1 ...`                                           | 2. Middleware           | `Rails::Rack::Logger` writes this as the request passes through. `::1` is your own machine (IPv6 localhost).                                                                                                                            |
| `Processing by HealthController#show as */*`                                  | 3. Router               | The router matched `GET /health` and picked `HealthController#show`. `*/*` is the format curl asked for (anything).                                                                                                                     |
| (no `Parameters:` line)                                                       | 3. Router               | That line appears only when the request has parameters, such as `/cars/42`.                                                                                                                                                             |
| (nothing)                                                                     | 4. Callbacks            | A new controller object is created and its `before_action` callbacks run. This controller has none, so nothing is logged.                                                                                                               |
| (nothing)                                                                     | 5. Action               | `show` runs. Its work shows up as the next lines.                                                                                                                                                                                       |
| `(209.1ms) SELECT 1 ...` (2.9ms)                                              | 6. Model / database     | `ActiveRecord::Base.connection.select_value` sent SQL to Postgres. The `/*action='show'...*/` comment is added by Rails so you can trace a slow query back to the controller.                                                           |
| `↳ app/controllers/health_controller.rb:3`                                    | 6. Model / database     | The line of your code that triggered the query.                                                                                                                                                                                         |
| `Completed 200 OK in 225ms (Views: 6.1ms \| ActiveRecord: 219.3ms ...)` (5ms) | 7 and 8. Render and out | `render json:` built the body, the response went back out through the middleware, and this line was written last. `Views` is the render time, `ActiveRecord` is the database time and `GC` is garbage collection (Ruby freeing memory). |

### Why the two requests differ

The response headers show the same timings:

```
1st:  x-runtime: 0.301840
      server-timing: start_processing.action_controller;dur=0.03, sql.active_record;dur=219.40, process_action.action_controller;dur=225.20
2nd:  x-runtime: 0.009192
      server-timing: start_processing.action_controller;dur=0.01, sql.active_record;dur=2.93, process_action.action_controller;dur=4.67
```

|               | 1st request | 2nd request |
| ------------- | ----------- | ----------- |
| `SELECT 1`    | 209.1ms     | 2.9ms       |
| Whole request | 225ms       | 5ms         |
| `GC`          | 142.0ms     | 0.0ms       |

The first request pays for warm-up: opening the Postgres connection, loading code, and a garbage collection. The second request shows the real cost of the endpoint, about 5ms. `ActiveRecord` (219.3ms) is below the request total (225ms), as it should be.

## 5. Middleware: the layers around your code

[middleware_output.txt](middleware_output.txt) is the real list for this app (`bin/rails middleware`). Between Puma and the router it has `HostAuthorization`, `RequestId`, `Rails::Rack::Logger`, `ShowExceptions` and `DebugExceptions`, among others.

There are no `Cookies` or `Session` layers. That is what `--api` removes.

**A layer can answer early.** I sent the same request with a made-up host name:

```
curl -H "Host: evil.com" localhost:3000/health   ->   HTTP/1.1 403 Forbidden
```

The log shows only `Blocked hosts: evil.com` ([blocked_host_output.txt](blocked_host_output.txt)). There is no `Started`, no `Processing` and no SQL. `HostAuthorization` rejected the request before the router and the controller. When a request never shows up in your controller, suspect a middleware.
