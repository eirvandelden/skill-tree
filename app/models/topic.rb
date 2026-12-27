class Topic < ApplicationRecord
  has_many :references, dependent: :destroy

  validates :name_nl, presence: true
  validates :name_en, presence: true
  validates :emoji, presence: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position) }

  # Topics that hold at least one eligible text for the kid.
  #: (User) -> ActiveRecord::Relation
  def self.with_texts_for(user)
    reference_ids = Passage.eligible_for(user).select(:reference_id)
    active.ordered.where(id: Reference.where(id: reference_ids).select(:topic_id))
  end

  #: (String | Symbol) -> String
  def name(language)
    language.to_s == "en" ? name_en : name_nl
  end
end
