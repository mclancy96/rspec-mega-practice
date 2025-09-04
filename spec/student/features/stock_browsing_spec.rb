require 'rails_helper'

RSpec.feature "Stock Browsing", type: :feature do
  let(:user) { create(:user) }

  before do
    # Create stocks with different attributes for browsing
    @chicken_stock = create(:stock, name: "Premium Chicken Stock", stock_type: "chicken", quantity: 50, unit: "liters")
    @beef_stock = create(:stock, name: "Organic Beef Stock", stock_type: "beef", quantity: 25, unit: "liters")
    @vegetable_stock = create(:stock, name: "Fresh Vegetable Stock", stock_type: "vegetable", quantity: 5, unit: "liters")
    @seafood_stock = create(:stock, name: "Seafood Broth", stock_type: "seafood", quantity: 15, unit: "cups")

    # Add some reviews to make browsing more realistic
    create(:review, stock: @chicken_stock, rating: 5, comment: "Excellent flavor!")
    create(:review, stock: @beef_stock, rating: 4, comment: "Very good quality")
    create(:review, stock: @chicken_stock, rating: 4, comment: "Great for soups")
  end

  scenario "User browses all available stocks" do
    visit stocks_path

    expect(page).to have_content("Stocks")
    expect(page).to have_content("Premium Chicken Stock")
    expect(page).to have_content("Organic Beef Stock")
    expect(page).to have_content("Fresh Vegetable Stock")
    expect(page).to have_content("Seafood Broth")
  end

  scenario "User browses stocks by type filter" do
    visit stocks_path

    # Test chicken filter
    select "chicken", from: "type"
    click_button "Filter"

    expect(page).to have_content("Premium Chicken Stock")
    expect(page).not_to have_content("Organic Beef Stock")
    expect(page).not_to have_content("Fresh Vegetable Stock")

    # Test beef filter
    select "beef", from: "type"
    click_button "Filter"

    expect(page).to have_content("Organic Beef Stock")
    expect(page).not_to have_content("Premium Chicken Stock")
    expect(page).not_to have_content("Fresh Vegetable Stock")
  end

  scenario "User searches for specific stocks" do
    visit stocks_path

    fill_in "search", with: "Premium"
    click_button "Search"

    expect(page).to have_content("Premium Chicken Stock")
    expect(page).not_to have_content("Organic Beef Stock")
    expect(page).not_to have_content("Fresh Vegetable Stock")
  end

  scenario "User searches with partial stock name" do
    visit stocks_path

    fill_in "search", with: "Organic"
    click_button "Search"

    expect(page).to have_content("Organic Beef Stock")
    expect(page).not_to have_content("Premium Chicken Stock")
  end

  scenario "User views stock details from browsing page" do
    visit stocks_path

    click_link "Premium Chicken Stock"

    expect(page).to have_content("Premium Chicken Stock")
    expect(page).to have_content("chicken")
    expect(page).to have_content("50")
    expect(page).to have_content("liters")
  end

  scenario "User sees stock quantities while browsing" do
    visit stocks_path

    expect(page).to have_content("50")  # chicken stock quantity
    expect(page).to have_content("25")  # beef stock quantity
    expect(page).to have_content("5")   # vegetable stock quantity
    expect(page).to have_content("15")  # seafood stock quantity
  end

  scenario "User identifies low stock items while browsing" do
    visit stocks_path

    # Should show warning for low stock items (quantity < 10)
    within("#stock_#{@vegetable_stock.id}") do
      expect(page).to have_css(".low-stock-warning")
    end

    # Should not show warning for adequate stock
    within("#stock_#{@chicken_stock.id}") do
      expect(page).not_to have_css(".low-stock-warning")
    end
  end

  scenario "User sees ratings while browsing stocks" do
    visit stocks_path

    # Chicken stock should show average rating (4.5 from two reviews: 5 and 4)
    within("#stock_#{@chicken_stock.id}") do
      expect(page).to have_content("4.5")
    end

    # Beef stock should show rating (4.0 from one review)
    within("#stock_#{@beef_stock.id}") do
      expect(page).to have_content("4.0")
    end
  end

  scenario "User browses and finds no results" do
    visit stocks_path

    fill_in "search", with: "NonexistentStock"
    click_button "Search"

    expect(page).to have_content("No stocks found")
    expect(page).not_to have_content("Premium Chicken Stock")
  end

  scenario "User clears search filters" do
    visit stocks_path

    # Apply a filter first
    fill_in "search", with: "Premium"
    click_button "Search"

    expect(page).to have_content("Premium Chicken Stock")
    expect(page).not_to have_content("Organic Beef Stock")

    # Clear the search
    fill_in "search", with: ""
    click_button "Search"

    expect(page).to have_content("Premium Chicken Stock")
    expect(page).to have_content("Organic Beef Stock")
    expect(page).to have_content("Fresh Vegetable Stock")
  end

  scenario "User browses stocks with mixed units" do
    visit stocks_path

    expect(page).to have_content("liters")
    expect(page).to have_content("cups")
  end
end
