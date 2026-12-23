require "test_helper"

# Capybara 3.40 resets Chrome with Storage.clearDataForOrigin(origin: "*"), which
# Chrome 159 rejects with "* is not a valid URL". Cookies are cleared in teardown instead.
module ChromeStorageResetFix
  def execute_cdp(command, **params)
    return if command == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  teardown { page.driver.browser.manage.delete_all_cookies }
end
