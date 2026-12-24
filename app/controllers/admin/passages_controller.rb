class Admin::PassagesController < Admin::BaseController
  #: () -> void
  def index
    @passages = Passage.includes(reference: %i[topic source]).where(status: params.fetch(:status, "draft"))
      .order(:reference_id, :position)
  end
end
