class User < ApplicationRecord
  include Appkit::Authenticatable
  include Appkit::UserTheming

  # Available locales
  AVAILABLE_LOCALES = %w[nl en it].freeze
  READING_LANGUAGES = %w[nl en].freeze

  # Enums
  enum :role, { user: 0, admin: 1 }, default: :user

  # Validations
  validates :name, presence: false
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true
  validates :locale, presence: true, inclusion: { in: AVAILABLE_LOCALES }
  validates :timezone, presence: true, inclusion: { in: ActiveSupport::TimeZone.all.map(&:name) }
  validates :level, inclusion: { in: Passage::Level::RANGE }
  validates :reading_language, inclusion: { in: READING_LANGUAGES }

  # Normalizations
  normalizes :name, with: ->(name) { name&.strip }
  normalizes :email, with: ->(email) { email.strip.downcase }

  has_many :readings, dependent: :destroy
  has_many :hidings, dependent: :destroy
  has_many :hidden_passages, through: :hidings, source: :passage

  # Set default locale
  after_initialize :set_defaults

  # A kid is a user without the admin role.
  #: () -> bool
  def kid?
    user?
  end

  # Gives the kid back every text they hid.
  #: () -> void
  def restore_hidden_passages
    hidings.destroy_all
  end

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
