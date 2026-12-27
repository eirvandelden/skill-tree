# Shows another text of the same topic; records no reading.
class Passages::SuccessorsController < ApplicationController
  #: () -> void
  def show
    passage = Passage.find_readable(Current.user, params[:passage_id])
    redirect_to(Passage.next_for(Current.user, passage.topic, except: passage) || passage)
  end
end
