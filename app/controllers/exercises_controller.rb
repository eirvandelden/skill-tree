# Third step of the kid flow: the topics that hold something to read.
class ExercisesController < ApplicationController
  #: () -> void
  def show
    head :not_found and return unless params[:id] == "text"

    @topics = Topic.with_texts_for(Current.user)
  end
end
