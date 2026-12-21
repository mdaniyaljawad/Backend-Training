class CreateCars < ActiveRecord::Migration[8.1]
  def change
    create_table :cars do |t|
      t.references :dealer, null: false, foreign_key: true
      t.string  :make,        null: false
      t.integer :year,        null: false
      t.integer :price_cents, null: false, default: 0
      t.string  :vin

      t.timestamps
    end
    add_index :cars, :vin, unique: true
  end
end
