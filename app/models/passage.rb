class Passage < ApplicationRecord
  STATUSES = %w[draft approved rejected].freeze
  MIRROR_JOIN = 'INNER JOIN passages mirror ON mirror.reference_id = "references".counterpart_id ' \
                "AND mirror.position = passages.position".freeze

  belongs_to :reference
  has_many :readings, dependent: :destroy
  has_many :hidings, dependent: :destroy

  validates :title, presence: true
  validates :body, presence: true
  validates :source_url, presence: true, format: { with: %r{\Ahttps://[^\s]+\z} }
  validates :position, presence: true, uniqueness: { scope: :reference_id }
  validates :level, inclusion: { in: Level::RANGE }
  validates :status, inclusion: { in: STATUSES }

  # Only approved passages ever reach a kid.
  scope :approved, -> { where(status: "approved") }

  # Approved passages in the kid's reading language, within their level, not hidden by them
  # (and whose counterpart is not hidden by them either).
  #: (User, ?Topic?) -> ActiveRecord::Relation
  def self.eligible_for(user, topic = nil)
    scope = approved.joins(reference: :source)
      .where(sources: { language: user.reading_language })
      .where(level: ..user.level)
      .where.not(id: Hiding.where(user_id: user.id).select(:passage_id))
      .where.not(id: with_hidden_counterpart(user).select("passages.id"))
    topic ? scope.where(references: { topic_id: topic.id }) : scope
  end

  # The approved passage a user may open: an eligible one, or the counterpart of one (any level).
  # Administrators may open any approved passage. Raises RecordNotFound otherwise.
  #: (User, untyped) -> Passage
  def self.find_readable(user, id)
    passage = approved.find(id)
    return passage if user.admin? || passage.readable_by?(user)

    raise ActiveRecord::RecordNotFound, "Couldn't find Passage with 'id'=#{id}"
  end

  # Passages whose counterpart the user hid, also when it was approved after the hiding.
  #: (User) -> ActiveRecord::Relation
  def self.with_hidden_counterpart(user)
    joins(:reference).joins(MIRROR_JOIN)
      .where("mirror.id IN (?)", Hiding.where(user_id: user.id).select(:passage_id))
  end

  # A random unread eligible passage, else another eligible one, else nil.
  #: (User, Topic, ?except: Passage?) -> Passage?
  def self.next_for(user, topic, except: nil)
    scope = eligible_for(user, topic)
    scope = scope.where.not(id: except.id) if except
    scope.order(Arel.sql("#{unread_first(user)}, RANDOM()")).first
  end

  #: (User) -> bool
  def readable_by?(user)
    eligible = Passage.eligible_for(user)
    [ self, counterpart ].compact.any? { |passage| eligible.exists?(passage.id) }
  end

  #: (User) -> void
  def hide_for(user)
    [ self, *counterparts ].each { |passage| Hiding.find_or_create_by!(user: user, passage: passage) }
  end

  #: (level: Integer) -> void
  def approve!(level:)
    update!(status: "approved", level: level)
  end

  #: () -> void
  def reject!
    update!(status: "rejected")
  end

  # The approved passage at the same position in the paired reference.
  #: () -> Passage?
  def counterpart
    Passage.approved.find_by(reference_id: reference.counterpart_id, position: position)
  end

  #: () -> String?
  def avi_label
    Level.avi_label(level) if language == "nl"
  end

  # The article link, parsed so only an https address can reach a link.
  #: () -> String
  def source_href
    URI.parse(source_url).to_s
  end

  #: () -> Topic
  def topic
    reference.topic
  end

  #: () -> String
  def language
    reference.language
  end

  #: (User) -> String
  def self.unread_first(user)
    done = Reading.unarchived.where(user_id: user.id).select(:passage_id).to_sql
    "CASE WHEN passages.id IN (#{done}) THEN 1 ELSE 0 END"
  end
  private_class_method :unread_first

  private

  def counterparts
    Passage.where(reference_id: reference.counterpart_id, position: position)
  end
end
