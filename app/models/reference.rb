class Reference < ApplicationRecord
  STATUSES = %w[pending importing done failed].freeze

  belongs_to :topic
  belongs_to :source
  belongs_to :counterpart, class_name: "Reference", optional: true
  has_many :passages, dependent: :destroy

  validates :page_title, presence: true
  validates :import_status, inclusion: { in: STATUSES }
  validate :counterpart_in_other_language
  validate :counterpart_points_back

  after_save :link_counterpart

  #: () -> String
  def language
    source.language
  end

  # Enqueues the import; the job calls #run_import.
  #: () -> void
  def import
    update!(import_status: "importing", import_error: nil)
    ImportReferenceJob.perform_later(self)
  end

  # Runs the import now and records its outcome.
  #: () -> void
  def run_import
    source.import(self)
    update!(import_status: "done", import_error: nil)
  rescue Source::Wikipedia::ImportError => error
    update!(import_status: "failed", import_error: error.message)
  end

  private

  def counterpart_in_other_language
    return unless counterpart

    errors.add(:counterpart, :same_language) if counterpart.language == language
  end

  def counterpart_points_back
    return unless counterpart

    taken = counterpart.counterpart_id.present? && counterpart.counterpart_id != id
    errors.add(:counterpart, :taken) if taken
  end

  def link_counterpart
    return unless counterpart && counterpart.counterpart_id != id

    counterpart.update_columns(counterpart_id: id)
  end
end
