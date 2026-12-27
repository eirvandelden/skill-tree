# Second step of the kid flow: the exercise types of one activity.
class ActivitiesController < ApplicationController
  #: () -> void
  def show
    @activity = params[:id]
    head :not_found unless @activity == "reading"
  end
end
