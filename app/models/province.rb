class Province < ApplicationRecord
  CODE_FORMAT = /\A[A-Z]{2}\z/
  RATE_RANGE = { greater_than_or_equal_to: 0, less_than: 1 }.freeze

  has_many :users, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :code, presence: true, uniqueness: true
  validates :code, format: { with: CODE_FORMAT, message: "must be 2 capital letters" }
  validates :gst_rate, :pst_rate, :hst_rate, presence: true, numericality: RATE_RANGE

  def total_tax_rate
    gst_rate + pst_rate + hst_rate
  end
end
