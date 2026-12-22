class CreateInspections < ActiveRecord::Migration[8.1]
  def change
    create_table :inspections do |t|
      t.references :car, null: false, foreign_key: true
      t.date   :inspected_on, null: false
      t.string :result,       null: false
      t.text   :notes

      t.timestamps
    end
  end
end
