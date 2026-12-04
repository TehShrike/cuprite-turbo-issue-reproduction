require "bundler/setup"

require "capybara"
require "capybara/cuprite"

require "test_bench"; TestBench.activate

require_relative "../app"

Capybara.server = :webrick

Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(app, headless: true)
end
