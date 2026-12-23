class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [ :show, :edit, :update, :destroy ]

  #: () -> void
  def index
    @users = User.all.order(created_at: :desc)
  end

  #: () -> void
  def show
  end

  #: () -> void
  def new
    @user = User.new(dyslexia_font: true)
  end

  #: () -> void
  def create
    @user = User.new(user_params)
    @user.role = requested_role
    @user.dyslexia_font = @user.kid? unless params[:user].key?(:dyslexia_font)

    if @user.save
      redirect_to admin_user_path(@user), notice: t(".success")
    else
      render :new, status: :unprocessable_entity
    end
  end

  #: () -> void
  def edit
  end

  #: () -> void
  def update
    return redirect_to edit_admin_user_path(@user), alert: t(".cannot_demote_self") if demoting_self?

    @user.role = requested_role
    if @user.update(user_params)
      redirect_to admin_user_path(@user), notice: t(".success")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  #: () -> void
  def destroy
    if @user == Current.user
      redirect_to admin_users_path, alert: t(".cannot_delete_self")
    else
      @user.destroy
      redirect_to admin_users_path, notice: t(".success")
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :name, :email, :password, :password_confirmation, :level, :reading_language, :dyslexia_font
    )
  end

  # The role is assigned apart from the other attributes, from the known roles only.
  def requested_role
    role = params.dig(:user, :role)
    User.roles.key?(role) ? role : @user.role
  end

  def demoting_self?
    @user == Current.user && requested_role != @user.role
  end
end
