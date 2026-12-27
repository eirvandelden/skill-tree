class Admin::ReadingsController < Admin::BaseController
  #: () -> void
  def index
    @readings = Reading.includes(:user, passage: :reference).order(completed_at: :desc).limit(200)
  end
end
