class Admin::Passages::RejectionsController < Admin::BaseController
  #: () -> void
  def create
    Passage.find(params[:passage_id]).reject!
    redirect_to admin_passages_path, notice: t(".success")
  end
end
