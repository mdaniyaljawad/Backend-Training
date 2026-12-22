class CarSerializer
  include Alba::Resource

  attributes :id, :make, :year, :price_cents, :vin, :sold_at

  one :dealer, resource: DealerSerializer
end
