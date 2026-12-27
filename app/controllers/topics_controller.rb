# Picks a text from the topic and sends the kid to it.
class TopicsController < ApplicationController
  #: () -> void
  def show
    @topic = Topic.active.find(params[:id])
    passage = Passage.next_for(Current.user, @topic)
    redirect_to passage if passage
  end
end
