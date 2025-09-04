class CreateRecipes < ActiveRecord::Migration[7.1]
  def change
    create_table :recipes do |t|
      t.string :name
      t.text :instructions
      t.integer :prep_time
      t.integer :cook_time
      t.string :difficulty
      t.references :stock, null: false, foreign_key: true

      t.timestamps
    end
  end
end
