class AddAttributesToStockAndRecipe < ActiveRecord::Migration[7.1]
  def change
    add_column :stocks, :cost_per_unit, :decimal, precision: 8, scale: 2
    add_column :recipes, :preparation_time, :integer
    add_column :recipes, :cooking_time, :integer
  end
end
