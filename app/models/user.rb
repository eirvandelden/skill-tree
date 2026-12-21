class User < ApplicationRecord
  include Appkit::Authenticatable
  include Appkit::UserTheming

  # Available locales
  AVAILABLE_LOCALES = %w[nl en it].freeze

  # Enums
  enum :role, { user: 0, admin: 1 }, default: :user

  # Validations
  validates :name, presence: false
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true
  validates :locale, presence: true, inclusion: { in: AVAILABLE_LOCALES }
  validates :timezone, presence: true, inclusion: { in: ActiveSupport::TimeZone.all.map(&:name) }

  # Normalizations
  normalizes :name, with: ->(name) { name&.strip }
  normalizes :email, with: ->(email) { email.strip.downcase }

  # Callbacks
  after_create_commit -> { SendWelcomeEmailJob.perform_later(self) }

  # Set default locale
  after_initialize :set_defaults

  # Return timezone as ActiveSupport::TimeZone object
  #: () -> ActiveSupport::TimeZone?
  def time_zone
    ActiveSupport::TimeZone[timezone]
  end

  private

  def set_defaults
    return unless new_record?

    self.locale ||= "en"
    self.timezone ||= "UTC"
  end
end
