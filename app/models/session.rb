class Session < ApplicationRecord
  include Appkit::SessionBehavior

  belongs_to :user

  after_create -> { user.touch(:last_login_at) }
end
