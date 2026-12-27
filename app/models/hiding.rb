class Hiding < ApplicationRecord
  belongs_to :user
  belongs_to :passage

  validates :passage_id, uniqueness: { scope: :user_id }
end
