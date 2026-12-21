class HidingsController < ApplicationController
  #: () -> void
  def create
    passage = Passage.approved.find(params[:passage_id])
    passage.hide_for(Current.user)
    topic = passage.reference.topic
    redirect_to Passage.next_for(Current.user, topic, except: passage) || topic
  end
end
