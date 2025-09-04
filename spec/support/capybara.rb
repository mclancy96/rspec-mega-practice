require 'capybara/rails'
require 'capybara/rspec'

Capybara.default_driver = :rack_test
Capybara.javascript_driver = :selenium_chrome_headless

RSpec.configure do |config|
  config.before(:each, type: :feature) do
    if Capybara.current_driver == :rack_test
      page.driver.header 'Accept', 'text/html'
    end
  end
end
