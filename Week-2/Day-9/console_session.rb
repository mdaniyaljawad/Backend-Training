dealer = Dealer.find(1)
dealer.cars.to_sql
dealer.cars.count
car = Car.find(1)
car.inspections.to_sql
car.inspections.pluck(:inspected_on, :result)
Car.available.to_sql
Car.cheaper_than(2_000_000).to_sql
Car.newest_first.to_sql
dealer.cars.available.cheaper_than(2_000_000).newest_first.to_sql
dealer.cars.available.where(make: "Toyota").to_sql
dealer.cars.available.cheaper_than(1_500_000).to_sql
dealer.cars.available.where(make: "Toyota").cheaper_than(1_500_000).order(:price_cents, :id).to_sql
dealer.cars.available.where(make: "Toyota").cheaper_than(1_500_000).order(:price_cents, :id).pluck(:id, :make, :price_cents)
Car.where(make: ["Kia", "Nissan"]).to_sql
Car.where(year: 2020..2024).to_sql
Car.where.not(make: "Kia").to_sql
Car.where(make: "Kia").or(Car.where(year: 2024)).to_sql
Car.select(:vin).order(price_cents: :asc).to_sql
Car.joins(:dealer).where(dealers: { city: "Dubai" }).to_sql
Car.joins(:dealer).where(dealers: { city: "Dubai" }).includes(:dealer).to_sql
Car.includes(:dealer).limit(3).to_sql
cars = Car.available; nil
cars.loaded?
cars = cars.where(make: "Kia"); nil
cars.loaded?
cars.to_a.size
cars.loaded?
Car.exists?(vin: "SEEDVIN0000000001")
Car.exists?(vin: "NOPE")
Car.available.count
Car.available.find_each(batch_size: 15).count
