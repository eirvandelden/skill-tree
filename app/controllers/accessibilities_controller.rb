# The signed-in user's own accessibility settings. Never takes a user id.
class AccessibilitiesController < ApplicationController
  #: () -> void
  def edit
    @user = Current.user
  end

  #: () -> void
  def update
    Current.user.update!(dyslexia_font: params.require(:user).fetch(:dyslexia_font))
    redirect_to edit_accessibility_path
  end
end
