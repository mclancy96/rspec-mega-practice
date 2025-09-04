# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🍲 Starting Nihar's Stock Tracker seed data..."

# Create Users
nihar = User.find_or_create_by!(email: "nihar@stocktracker.com") do |user|
  user.name = "Nihar"
  user.role = "admin"
end

chef_gordon = User.find_or_create_by!(email: "gordon@stocktracker.com") do |user|
  user.name = "Gordon Ramsay"
  user.role = "chef"
end

assistant_julia = User.find_or_create_by!(email: "julia@stocktracker.com") do |user|
  user.name = "Julia Child"
  user.role = "assistant"
end

puts "✅ Created #{User.count} users"

# Create Kitchens
main_kitchen = Kitchen.find_or_create_by!(name: "Main Kitchen") do |kitchen|
  kitchen.location = "123 Soup Street, Brothtown"
  kitchen.capacity = 1000
  kitchen.manager = "Chef Gordon"
end

backup_kitchen = Kitchen.find_or_create_by!(name: "Backup Kitchen") do |kitchen|
  kitchen.location = "456 Stock Avenue, Simmerville"
  kitchen.capacity = 500
  kitchen.manager = "Julia Child"
end

puts "✅ Created #{Kitchen.count} kitchens"

# Create Ingredients
ingredients_data = [
  { name: "Chicken Bones", category: "bone", unit: "pounds" },
  { name: "Beef Bones", category: "bone", unit: "pounds" },
  { name: "Onions", category: "vegetable", unit: "pieces" },
  { name: "Carrots", category: "vegetable", unit: "pieces" },
  { name: "Celery", category: "vegetable", unit: "pieces" },
  { name: "Bay Leaves", category: "herb", unit: "pieces" },
  { name: "Salt", category: "seasoning", unit: "tablespoons" },
  { name: "Black Pepper", category: "spice", unit: "teaspoons" },
  { name: "Fish Bones", category: "bone", unit: "pounds" },
  { name: "Mushrooms", category: "vegetable", unit: "ounces" }
]

ingredients_data.each do |ing_data|
  Ingredient.find_or_create_by!(name: ing_data[:name]) do |ingredient|
    ingredient.category = ing_data[:category]
    ingredient.unit = ing_data[:unit]
  end
end

puts "✅ Created #{Ingredient.count} ingredients"

# Create Stocks
stocks_data = [
  { name: "Nihar's Famous Chicken Stock", stock_type: "chicken", description: "The stock that started it all! Made with love and a secret blend of spices.", quantity: 50, unit: "liters" },
  { name: "Mighty Beef Bone Broth", stock_type: "beef", description: "Rich and hearty beef stock perfect for French onion soup.", quantity: 25, unit: "liters" },
  { name: "Garden Vegetable Stock", stock_type: "vegetable", description: "Light and flavorful vegetable stock for the health-conscious.", quantity: 75, unit: "liters" },
  { name: "Ocean's Bounty Seafood Stock", stock_type: "seafood", description: "Made from the finest fish bones and shells.", quantity: 15, unit: "liters" },
  { name: "Grandmother's Bone Broth", stock_type: "bone_broth", description: "Slow-simmered for 24 hours for maximum nutrition.", quantity: 8, unit: "liters" },
  { name: "Mushroom Magic Stock", stock_type: "mushroom", description: "Umami-rich mushroom stock that will blow your mind.", quantity: 30, unit: "liters" }
]

stocks_data.each do |stock_data|
  Stock.find_or_create_by!(name: stock_data[:name]) do |stock|
    stock.stock_type = stock_data[:stock_type]
    stock.description = stock_data[:description]
    stock.quantity = stock_data[:quantity]
    stock.unit = stock_data[:unit]
    stock.created_by = [ nihar, chef_gordon, assistant_julia ].sample
  end
end

puts "✅ Created #{Stock.count} stocks"

# Create Reviews
Stock.all.each do |stock|
  rand(2..5).times do
    Review.create!(
      stock: stock,
      rating: rand(3..5),
      comment: [
        "This stock is absolutely amazing! Perfect for my soup recipes.",
        "Great quality and flavor. Highly recommend!",
        "Good stock, but could use a bit more seasoning.",
        "Excellent for making risotto. Very rich and flavorful.",
        "My customers love soups made with this stock!",
        "Perfect consistency and taste. Will order again.",
        "Not bad, but I've had better. Still usable though.",
        "Outstanding quality! This is now my go-to stock."
      ].sample,
      reviewer_name: [
        "Chef Marco", "Sarah the Soup Lady", "Restaurant Owner Bob",
        "Home Cook Jenny", "Culinary Student Mike", "Food Critic Lisa",
        "Grandma Rose", "Professional Chef Alex"
      ].sample
    )
  end
end

puts "✅ Created #{Review.count} reviews"

# Create some Recipes
chicken_stock = Stock.find_by(name: "Nihar's Famous Chicken Stock")
beef_stock = Stock.find_by(name: "Mighty Beef Bone Broth")

if chicken_stock
  recipe = Recipe.find_or_create_by!(name: "Classic Chicken Stock Recipe") do |r|
    r.stock = chicken_stock
    r.instructions = "1. Roast chicken bones at 400°F for 30 minutes. 2. Add to large pot with vegetables. 3. Cover with water and simmer for 4-6 hours. 4. Strain and cool."
    r.prep_time = 30
    r.cook_time = 360
    r.difficulty = "medium"
  end

  # Add ingredients to recipe
  [
    { ingredient: Ingredient.find_by(name: "Chicken Bones"), quantity: 3 },
    { ingredient: Ingredient.find_by(name: "Onions"), quantity: 2 },
    { ingredient: Ingredient.find_by(name: "Carrots"), quantity: 3 },
    { ingredient: Ingredient.find_by(name: "Celery"), quantity: 3 }
  ].each do |recipe_ing|
    RecipeIngredient.find_or_create_by!(
      recipe: recipe,
      ingredient: recipe_ing[:ingredient],
      quantity: recipe_ing[:quantity]
    )
  end
end

puts "✅ Created recipes and recipe ingredients"

# Create Stock Batches
Stock.all.each do |stock|
  rand(1..3).times do |i|
    StockBatch.create!(
      stock: stock,
      kitchen: [ main_kitchen, backup_kitchen ].sample,
      batch_number: "BATCH-#{stock.stock_type.upcase}-#{Date.current.strftime('%Y%m%d')}-#{i+1}",
      production_date: rand(30.days).seconds.ago.to_date,
      expiration_date: rand(30..180).days.from_now.to_date,
      quantity: rand(5..50)
    )
  end
end

puts "✅ Created #{StockBatch.count} stock batches"

puts "🎉 Seed data completed! Nihar's Stock Tracker is ready to go!"
puts "📊 Summary:"
puts "   - #{User.count} users"
puts "   - #{Kitchen.count} kitchens"
puts "   - #{Ingredient.count} ingredients"
puts "   - #{Stock.count} stocks"
puts "   - #{Recipe.count} recipes"
puts "   - #{Review.count} reviews"
puts "   - #{StockBatch.count} stock batches"
