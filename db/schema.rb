# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 20_250_904_155_151) do
  create_table 'ingredients', force: :cascade do |t|
    t.string 'name'
    t.string 'category'
    t.string 'unit'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
  end

  create_table 'kitchens', force: :cascade do |t|
    t.string 'name'
    t.string 'location'
    t.integer 'capacity'
    t.string 'manager'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
  end

  create_table 'recipe_ingredients', force: :cascade do |t|
    t.integer 'recipe_id', null: false
    t.integer 'ingredient_id', null: false
    t.decimal 'quantity'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['ingredient_id'], name: 'index_recipe_ingredients_on_ingredient_id'
    t.index ['recipe_id'], name: 'index_recipe_ingredients_on_recipe_id'
  end

  create_table 'recipes', force: :cascade do |t|
    t.string 'name'
    t.text 'instructions'
    t.integer 'prep_time'
    t.integer 'cook_time'
    t.string 'difficulty'
    t.integer 'stock_id', null: false
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.integer 'preparation_time'
    t.integer 'cooking_time'
    t.index ['stock_id'], name: 'index_recipes_on_stock_id'
  end

  create_table 'reviews', force: :cascade do |t|
    t.integer 'rating'
    t.text 'comment'
    t.string 'reviewer_name'
    t.integer 'stock_id', null: false
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['stock_id'], name: 'index_reviews_on_stock_id'
  end

  create_table 'stock_batches', force: :cascade do |t|
    t.string 'batch_number'
    t.date 'production_date'
    t.date 'expiration_date'
    t.integer 'quantity'
    t.integer 'stock_id', null: false
    t.integer 'kitchen_id', null: false
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['kitchen_id'], name: 'index_stock_batches_on_kitchen_id'
    t.index ['stock_id'], name: 'index_stock_batches_on_stock_id'
  end

  create_table 'stocks', force: :cascade do |t|
    t.string 'name'
    t.string 'stock_type'
    t.text 'description'
    t.integer 'quantity'
    t.string 'unit'
    t.integer 'created_by_id', null: false
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.decimal 'cost_per_unit', precision: 8, scale: 2
    t.index ['created_by_id'], name: 'index_stocks_on_created_by_id'
  end

  create_table 'users', force: :cascade do |t|
    t.string 'name'
    t.string 'email'
    t.string 'role'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
  end

  add_foreign_key 'recipe_ingredients', 'ingredients'
  add_foreign_key 'recipe_ingredients', 'recipes'
  add_foreign_key 'recipes', 'stocks'
  add_foreign_key 'reviews', 'stocks'
  add_foreign_key 'stock_batches', 'kitchens'
  add_foreign_key 'stock_batches', 'stocks'
  add_foreign_key 'stocks', 'users', column: 'created_by_id'
end
