class Reading < ApplicationRecord
  belongs_to :user
  belongs_to :passage

  validates :completed_at, presence: true

  scope :unarchived, -> { where(archived_at: nil) }

  # Records a finished text. When every eligible text in its topic is read,
  # the kid's readings in that topic are archived (kept, not deleted).
  #: (user: User, passage: Passage) -> Reading
  def self.complete!(user:, passage:)
    transaction do
      create!(user: user, passage: passage, completed_at: Time.current).tap do
        archive_topic(user, passage.reference.topic) if finished?(user, passage.reference.topic)
      end
    end
  end

  #: (User, Topic) -> bool
  def self.finished?(user, topic)
    read_ids = unarchived.where(user_id: user.id).select(:passage_id)
    Passage.eligible_for(user, topic).where.not(id: read_ids).none?
  end
  private_class_method :finished?

  #: (User, Topic) -> void
  def self.archive_topic(user, topic)
    topic_passages = Passage.joins(:reference).where(references: { topic_id: topic.id }).select(:id)
    unarchived.where(user_id: user.id, passage_id: topic_passages).update_all(archived_at: Time.current)
  end
  private_class_method :archive_topic
end
