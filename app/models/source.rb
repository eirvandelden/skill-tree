class Source < ApplicationRecord
  KINDS = %w[wikipedia].freeze

  has_many :references, dependent: :destroy

  validates :kind, inclusion: { in: KINDS }
  validates :host, presence: true
  validates :language, presence: true

  # Fetches the reference's page and stores it as draft passages.
  #: (Reference) -> void
  def import(reference)
    importer.import(reference)
  end

  private

  def importer
    Source::Wikipedia.new(self)
  end
end
