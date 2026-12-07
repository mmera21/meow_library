class Page < ApplicationRecord
  SLUG_FORMAT = /\A[a-z0-9-]+\z/
  SLUG_MESSAGE = "only lowercase letters, numbers and dashes".freeze

  validates :title, :content, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :slug, format: { with: SLUG_FORMAT, message: SLUG_MESSAGE }
end
