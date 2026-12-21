#!/usr/bin/env bash
B=http://localhost:3000/api/v1
H='Content-Type: application/json'
run() { printf '\n$ %s\n' "$*"; "$@" -s -i -w '\n' | grep -v -E '^(x-|referrer|vary|etag|cache-control|date|server-timing|content-length)' ; }

run curl "$B/cars"
run curl -X POST "$B/cars" -H "$H" -d '{"car":{"make":"Toyota","model":"Corolla","year":2021,"price_cents":1850000}}'
run curl -X POST "$B/cars" -H "$H" -d '{"make":"Honda","model":"Civic","year":2022,"price_cents":2400000}'
run curl "$B/cars"
run curl "$B/cars/1"
run curl -X PATCH "$B/cars/1" -H "$H" -d '{"car":{"price_cents":1750000}}'
run curl -X DELETE "$B/cars/2"
run curl "$B/cars/2"
run curl -X POST "$B/cars" -H "$H" -d '{"car":{"make":"","model":"X","year":1800,"price_cents":-5}}'
run curl -X PATCH "$B/cars/1" -H "$H" -d '{"car":{"year":"abc"}}'
run curl -X POST "$B/cars" -H "$H" -d '{}'
run curl -X POST "$B/cars" -H "$H" -d '{"car":{"make":"BMW","model":"X5","year":2020,"price_cents":5000000,"id":99,"admin":true}}'
run curl -X DELETE "$B/cars/999"
