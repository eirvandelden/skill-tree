class PassagesController < ApplicationController
  before_action :set_passage

  #: () -> void
  def show
    @topic = @passage.reference.topic
    @counterpart = @passage.counterpart
    @next = Passage.next_for(Current.user, @topic, except: @passage)
  end

  # Shows another text of the same topic; records no reading.
  #: () -> void
  def next
    topic = @passage.reference.topic
    redirect_to(Passage.next_for(Current.user, topic, except: @passage) || @passage)
  end

  private

  def set_passage
    @passage = Passage.find_readable(Current.user, params[:id])
  end
end
