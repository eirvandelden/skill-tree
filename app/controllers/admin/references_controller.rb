class Admin::ReferencesController < Admin::BaseController
  #: () -> void
  def index
    @references = Reference.includes(:topic, :source, :counterpart).order(:topic_id, :source_id)
  end
end
