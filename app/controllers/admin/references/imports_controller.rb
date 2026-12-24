class Admin::References::ImportsController < Admin::BaseController
  #: () -> void
  def create
    Reference.find(params[:reference_id]).import
    redirect_to admin_references_path, notice: t(".started")
  end
end
