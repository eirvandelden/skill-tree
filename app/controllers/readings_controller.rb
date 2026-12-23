class ReadingsController < ApplicationController
  #: () -> void
  def create
    passage = Passage.find_readable(Current.user, params[:passage_id])
    Reading.complete!(user: Current.user, passage: passage)
    redirect_to Passage.next_for(Current.user, passage.reference.topic, except: passage) || passage.reference.topic
  end
end
