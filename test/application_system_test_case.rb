require "test_helper"
require "capybara/cuprite"

# js_errors is off because Chrome rejects the same-origin view transition meta tag in
# headless mode ("ViewTransition opt-in disabled"). The rejection is harmless for users.
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :cuprite, screen_size: [ 1400, 1400 ], options: { headless: true, js_errors: false }
end
