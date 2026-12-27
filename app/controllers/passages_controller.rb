class PassagesController < ApplicationController
  before_action :set_passage

  #: () -> void
  def show
    @topic = @passage.topic
    @counterpart = @passage.counterpart
    @next = Passage.next_for(Current.user, @topic, except: @passage)
  end

  private

  def set_passage
    @passage = Passage.find_readable(Current.user, params[:id])
  end
end
