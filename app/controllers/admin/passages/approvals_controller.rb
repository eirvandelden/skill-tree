class Admin::Passages::ApprovalsController < Admin::BaseController
  #: () -> void
  def create
    Passage.find(params[:passage_id]).approve!(level: params.require(:passage).fetch(:level).to_i)
    redirect_to admin_passages_path, notice: t(".success")
  rescue ActiveRecord::RecordInvalid => error
    redirect_to admin_passages_path, alert: error.record.errors.full_messages.to_sentence
  end
end
