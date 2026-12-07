class User < ApplicationRecord
  POSTAL_CODE_FORMAT = /\A[A-Za-z]\d[A-Za-z] ?\d[A-Za-z]\d\z/

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :province, optional: true
  has_many :orders, dependent: :restrict_with_error

  validates :postal_code, allow_blank: true, format: {
    with: POSTAL_CODE_FORMAT, message: "must look like R3L 1Y5"
  }
  validates :address, :city, length: { maximum: 255 }
  validates :address, :city, :postal_code, :province, presence: true, on: :checkout

  def checkout_ready?
    [address, city, postal_code, province].all?(&:present?)
  end

  def shipping_address_line
    "#{address}, #{city}, #{province.code} #{postal_code.upcase}"
  end
end
