class CreateStockBatches < ActiveRecord::Migration[7.1]
  def change
    create_table :stock_batches do |t|
      t.string :batch_number
      t.date :production_date
      t.date :expiration_date
      t.integer :quantity
      t.references :stock, null: false, foreign_key: true
      t.references :kitchen, null: false, foreign_key: true

      t.timestamps
    end
  end
end
