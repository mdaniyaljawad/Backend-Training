#!/usr/bin/env bash
B=http://localhost:3000/api/v1

call() {
  method=$1; path=$2; body=$3
  printf '\n$ curl -X %s "%s"%s\n' "$method" "$path" "${body:+ -d '$body'}"
  if [ -n "$body" ]; then
    code=$(curl -s -o /tmp/day10_body -w '%{http_code}' -X "$method" "$B$path" -H 'Content-Type: application/json' -d "$body")
  else
    code=$(curl -s -o /tmp/day10_body -w '%{http_code}' -X "$method" "$B$path")
  fi
  printf 'HTTP %s\n' "$code"
  python3 - <<'PY'
import json
d = json.load(open('/tmp/day10_body'))
if isinstance(d.get('data'), list):
    print("meta:", json.dumps(d['meta']))
    for c in d['data'][:3]:
        print(f"  id={c['id']:<3} {c['make']:<7} {c['price_cents']:>8}  dealer={c['dealer']['name']}")
    if len(d['data']) > 3:
        print(f"  ... {len(d['data'])} cars in this page")
else:
    print(json.dumps(d, indent=2))
PY
}

call GET  "/cars"
call GET  "/cars?page=2"
call GET  "/cars?per_page=10&page=4"
call GET  "/cars?per_page=1000"
call GET  "/cars?make=Kia&max_price_cents=2000000"
call GET  "/dealers/2/cars?per_page=5"
call GET  "/cars/1"
call GET  "/cars/0"
call POST "/cars" '{"car":{"dealer_id":1,"make":"Honda","year":2023,"price_cents":2900000}}'
call POST "/cars" '{"car":{"dealer_id":1,"make":"","year":1800,"price_cents":-5}}'
call POST "/cars" '{"car":{"dealer_id":0,"make":"Honda","year":2023,"price_cents":1}}'
call POST "/cars" '{}'
