class CreateDealers < ActiveRecord::Migration[8.1]
  def change
    create_table :dealers do |t|
      t.string :name, null: false
      t.string :city, null: false

      t.timestamps
    end
    add_index :dealers, :name, unique: true
  end
end
