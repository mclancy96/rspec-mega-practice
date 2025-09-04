class CreateKitchens < ActiveRecord::Migration[7.1]
  def change
    create_table :kitchens do |t|
      t.string :name
      t.string :location
      t.integer :capacity
      t.string :manager

      t.timestamps
    end
  end
end
