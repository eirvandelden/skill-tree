class Admin::HidingsController < Admin::BaseController
  #: () -> void
  def index
    @kids = User.user.includes(hidings: :passage).select { |kid| kid.hidings.any? }
  end

  #: () -> void
  def destroy
    User.find(params[:user_id]).restore_hidden_passages
    redirect_to admin_hidings_path, notice: t(".success")
  end
end
