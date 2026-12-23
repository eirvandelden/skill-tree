module Authorization
  extend ActiveSupport::Concern

  private

  def ensure_admin
    unless Current.user&.admin?
      redirect_to root_path, alert: t("authorization.admin_required")
    end
  end
end
