class Admin::PassagesController < Admin::BaseController
  before_action :set_passage, only: %i[approve reject]

  #: () -> void
  def index
    @passages = Passage.includes(reference: %i[topic source]).where(status: params.fetch(:status, "draft"))
      .order(:reference_id, :position)
  end

  #: () -> void
  def approve
    @passage.approve!(level: params.require(:passage).fetch(:level).to_i)
    redirect_to admin_passages_path, notice: t(".success")
  rescue ActiveRecord::RecordInvalid => error
    redirect_to admin_passages_path, alert: error.record.errors.full_messages.to_sentence
  end

  #: () -> void
  def reject
    @passage.reject!
    redirect_to admin_passages_path, notice: t(".success")
  end

  private

  def set_passage
    @passage = Passage.find(params[:id])
  end
end
