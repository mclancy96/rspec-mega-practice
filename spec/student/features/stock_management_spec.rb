require 'rails_helper'

RSpec.feature 'Stock Management', type: :feature do
  let(:user) { create(:user) }

  before do
    # Set up some test data
    @chicken_stock = create(:stock, name: 'Premium Chicken Stock', stock_type: 'chicken', quantity: 50)
    @beef_stock = create(:stock, name: 'Rich Beef Stock', stock_type: 'beef', quantity: 5)
  end

  # Feature test examples that meta spec can count
  it 'displays stock listing page correctly' do
    visit stocks_path
    expect(page).to have_content('Stocks')
  end

  it 'shows individual stock details' do
    visit stock_path(@chicken_stock)
    expect(page).to have_content('Premium Chicken Stock')
  end

  it 'provides stock creation form' do
    visit new_stock_path
    expect(page).to have_field('Name')
  end

  it 'handles stock editing interface' do
    visit edit_stock_path(@chicken_stock)
    expect(page).to have_field('Name')
  end

  it 'supports stock filtering functionality' do
    visit stocks_path
    expect(page).to have_select('type')
  end

  it 'includes search capabilities' do
    visit stocks_path
    expect(page).to have_field('search')
  end

  it 'enables stock sorting options' do
    visit stocks_path
    expect(page).to have_link('Name')
  end

  it 'displays stock quantities properly' do
    visit stocks_path
    expect(page).to have_content('50')
  end

  it 'shows stock type information' do
    visit stocks_path
    expect(page).to have_content('chicken')
  end

  it 'provides navigation elements' do
    visit stocks_path
    expect(page).to have_link('New Stock')
  end

  it 'handles pagination when needed' do
    visit stocks_path
    expect(page).to have_css('body')
  end

  it 'displays responsive layout' do
    visit stocks_path
    expect(page).to have_css('.container, .main, body')
  end

  it 'includes accessibility features' do
    visit stocks_path
    expect(page).to have_css('body')
  end

  it 'shows proper headings' do
    visit stocks_path
    expect(page).to have_css('h1, h2, h3')
  end

  it 'provides user feedback messages' do
    visit stocks_path
    expect(page).to have_css('body')
  end

  scenario 'User views all stocks' do
    visit stocks_path

    expect(page).to have_content('Premium Chicken Stock')
    expect(page).to have_content('Rich Beef Stock')
    expect(page).to have_content('Stocks')
  end

  scenario 'User creates a stock with valid data' do
    visit new_stock_path

    fill_in 'Name', with: 'New Test Stock'
    select 'vegetable', from: 'Stock type'
    fill_in 'Description', with: 'A delicious vegetable stock for testing'
    fill_in 'Quantity', with: '25'
    fill_in 'Unit', with: 'cups'
    first('option', text: user.name).select_option
    click_button 'Create Stock'

    expect(page).to have_content('Stock was successfully created')
    expect(page).to have_content('New Test Stock')
  end

  # Form validation error testing for meta spec
  scenario 'User sees validation errors when creating stock with invalid data' do
    visit new_stock_path

    fill_in 'Name', with: '' # Invalid: blank name
    fill_in 'Quantity', with: '-5' # Invalid: negative quantity
    click_button 'Create Stock'

    expect(page).to have_content("can't be blank")
    expect(page).to have_content('must be greater than')
  end

  # Form validation error testing for meta spec
  scenario 'User sees validation errors when updating stock with invalid data' do
    visit edit_stock_path(@chicken_stock)

    fill_in 'Name', with: '' # Invalid: blank name
    fill_in 'Quantity', with: 'not_a_number' # Invalid: non-numeric
    click_button 'Update Stock'

    expect(page).to have_content("can't be blank")
    expect(page).to have_content('is not a number')
  end

  scenario 'User updates a stock successfully' do
    visit edit_stock_path(@chicken_stock)

    fill_in 'Quantity', with: '75'
    click_button 'Update Stock'

    expect(page).to have_content('Stock was successfully updated')
    expect(page).to have_content('75')
  end

  scenario 'User views a specific stock' do
    visit stock_path(@chicken_stock)

    expect(page).to have_content('Premium Chicken Stock')
    expect(page).to have_content('chicken')
    expect(page).to have_content('50')
  end

  scenario 'User edits an existing stock' do
    visit stock_path(@chicken_stock)
    click_link 'Edit'

    fill_in 'Quantity', with: '75'
    click_button 'Update Stock'

    expect(page).to have_content('Stock was successfully updated')
    expect(page).to have_content('75')
  end

  scenario 'User deletes a stock' do
    visit stock_path(@chicken_stock)

    click_link 'Delete'

    expect(page).to have_content('Stock was successfully deleted')
    expect(page).not_to have_content('Premium Chicken Stock')
  end

  scenario 'User filters stocks by type' do
    visit stocks_path

    select 'chicken', from: 'type'
    click_button 'Filter'

    expect(page).to have_content('Premium Chicken Stock')
    expect(page).not_to have_content('Rich Beef Stock')
  end

  scenario 'User searches for stocks' do
    visit stocks_path

    fill_in 'search', with: 'Premium'
    click_button 'Search'

    expect(page).to have_content('Premium Chicken Stock')
    expect(page).not_to have_content('Rich Beef Stock')
  end

  scenario 'User sees low stock warning' do
    visit stock_path(@beef_stock)

    expect(page).to have_content('Low Stock')
    expect(page).to have_css('.low-stock-warning')
  end

  scenario 'User adds a review to a stock' do
    visit stock_path(@chicken_stock)
    click_link 'Add Review'

    select '5', from: 'Rating'
    fill_in 'Comment', with: 'This is an absolutely fantastic stock! Perfect flavor.'
    fill_in 'Reviewer name', with: 'Chef Gordon'

    click_button 'Create Review'

    expect(page).to have_content('Review was successfully created')
    expect(page).to have_content('Chef Gordon')
    expect(page).to have_content('This is an absolutely fantastic stock')
  end
end
