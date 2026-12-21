dealer = Dealer.first
car = Car.create!(dealer: dealer, make: "Toyota", year: 2021, price_cents: 1_850_000, vin: " jt2bf22k1w0123456 ")
car.vin
Car.find(car.id).make
Car.find(999_999)
Car.find_by(vin: "JT2BF22K1W0123456")&.make
Car.find_by(vin: "NOPE")
Car.where(make: "Zzz")
Car.where(make: "Zzz").first
Car.where(make: "Toyota").order(year: :desc).limit(3).map { |c| [c.vin, c.year] }
Car.where(make: "Toyota").to_sql
Car.where(make: "Toyota").order(year: :desc).class
car.update!(price_cents: 1_750_000)
car.price_cents
car.update(year: nil)
car.errors.full_messages
car.reload.year
car.update!(year: nil)
Car.create(year: nil).persisted?
c = Car.new(make: "", year: 1800)
c.valid?
c.errors.full_messages
c.errors.as_json
Car.create!(dealer: dealer, make: "Kia", year: 2020, vin: "JT2BF22K1W0123456")
row = { dealer_id: dealer.id, make: "Kia", year: 2020, vin: "JT2BF22K1W0123456", created_at: Time.current, updated_at: Time.current }
Car.insert_all([row]).rows
Car.insert_all!([row])
Car.insert_all!([row.merge(vin: "NEWVIN1", make: nil)])
Car.insert_all!([row.merge(vin: "NEWVIN2", dealer_id: 999_999)])
d = Dealer.first
d.cars.count
d.destroy
d.errors.full_messages
Dealer.create!(name: "Marina Motors", city: "Dubai")
Car.count
car.destroy.destroyed?
Car.count
other = Car.where(make: "Kia").first
other.delete
other.destroyed?
Car.count
