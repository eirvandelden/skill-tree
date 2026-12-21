class Admin::ReferencesController < Admin::BaseController
  #: () -> void
  def index
    @references = Reference.includes(:topic, :source, :counterpart).order(:topic_id, :source_id)
  end

  #: () -> void
  def import
    Reference.find(params[:id]).import
    redirect_to admin_references_path, notice: t(".started")
  end
end
