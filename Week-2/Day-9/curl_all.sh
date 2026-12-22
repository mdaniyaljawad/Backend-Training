#!/usr/bin/env bash
B=http://localhost:3000/api/v1

show() {
  printf '\n$ curl "%s"\n' "$1"
  body=$(curl -s -o /tmp/day9_body -w '%{http_code}' "$B$1")
  printf 'HTTP %s\n' "$body"
  python3 - <<'PY'
import json
d = json.load(open('/tmp/day9_body'))
if isinstance(d, list):
    print(f"{len(d)} cars")
    for c in d:
        print(f"  id={c['id']:<3} {c['make']:<7} {c['price_cents']:>8}  sold_at={c['sold_at']}")
else:
    print(json.dumps(d))
PY
}

show "/dealers/1/cars"
show "/dealers/1/cars?make=Toyota"
show "/dealers/1/cars?max_price_cents=1500000"
show "/dealers/1/cars?make=Toyota&max_price_cents=1500000"
show "/dealers/1/cars?make=Zzz"
show "/dealers/999/cars"
show "/dealers/1/cars?max_price_cents=abc"
