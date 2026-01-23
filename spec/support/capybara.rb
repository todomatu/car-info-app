# frozen_string_literal: true

require 'capybara/rspec'

# デフォルトドライバ（JS不要のテスト用）
Capybara.default_driver = :rack_test

# JS必須のテスト用ドライバ
Capybara.javascript_driver = :selenium_chrome_headless

# タイムアウト設定
Capybara.default_max_wait_time = 5

# サーバー設定
Capybara.server = :puma, { Silent: true }

# Selenium Chrome Headless の設定
Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--disable-gpu')
  options.add_argument('--window-size=1400,1400')

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    driven_by :selenium_chrome_headless
  end
end
