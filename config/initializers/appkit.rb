Appkit.configure do |config|
  # Display name used in the PWA manifest and login page.
  config.app_name = -> { Rails.application.class.module_parent_name }

  # Theme color used in the PWA manifest and browser chrome.
  config.brand_color = "#0000ff" # TODO: replace with your app's real brand color

  # This template's User model already uses :email/:locale, matching the
  # engine's defaults, so email_attribute/locale_attribute need no overrides.
  # config.email_attribute = :email
  # config.locale_attribute = :locale

  # Shows the timezone field on the preferences form (this template's User
  # model already has a :timezone column).
  config.timezone_attribute = :timezone

  # This template's role enum uses :admin (not the engine default
  # :administrator) - the FirstRun bootstrap flow needs to know that.
  config.first_run = ->(user_params) { User.create!(user_params.merge(role: :admin)) }
end
