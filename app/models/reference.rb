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
    fail_import(error.message)
  rescue ActiveRecord::RecordInvalid => error
    fail_import("Import failed: #{error.message}")
  end

  private

  def counterpart_in_other_language
    other = counterpart
    return unless other

    errors.add(:counterpart, :same_language) if other.language == language
  end

  def counterpart_points_back
    other = counterpart
    return unless other

    taken = other.counterpart_id.present? && other.counterpart_id != id
    errors.add(:counterpart, :taken) if taken
  end

  def link_counterpart
    other = counterpart
    return unless other && other.counterpart_id != id

    other.update_columns(counterpart_id: id)
  end

  #: (String) -> void
  def fail_import(message)
    update!(import_status: "failed", import_error: message)
  end
end
