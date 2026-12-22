class AddSoldAtToCars < ActiveRecord::Migration[8.1]
  def change
    add_column :cars, :sold_at, :datetime
  end
end
