class ApplicationController < ActionController::Base
  include Appkit::Authentication

  before_action :set_locale
  around_action :set_time_zone, if: -> { Current.user }

  private

  def set_locale
    I18n.locale = Current.user&.locale || I18n.default_locale
  end

  def set_time_zone(&block)
    Time.use_zone(Current.user.time_zone, &block)
  end
include GearedPagination::Controller

include Authorization
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
