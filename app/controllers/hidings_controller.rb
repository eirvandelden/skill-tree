class HidingsController < ApplicationController
  #: () -> void
  def create
    passage = Passage.find_readable(Current.user, params[:passage_id])
    passage.hide_for(Current.user)
    topic = passage.reference.topic
    redirect_to Passage.next_for(Current.user, topic, except: passage) || topic
  end
end
