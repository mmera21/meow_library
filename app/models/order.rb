class Order < ApplicationRecord
  STATUSES = %w[pending paid shipped].freeze

  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :subtotal, :total, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :gst_rate, :pst_rate, :hst_rate, presence: true,
                                             numericality: { greater_than_or_equal_to: 0, less_than: 1 }
  validates :shipping_address, presence: true

  # Copies prices and tax rates as they are right now, so later changes never touch this order.
  def self.build_from_cart(user, cart)
    province = user.province
    order = user.orders.build(
      status: "pending",
      subtotal: cart.subtotal,
      gst_rate: province.gst_rate,
      pst_rate: province.pst_rate,
      hst_rate: province.hst_rate,
      shipping_address: user.shipping_address_line
    )
    cart.lines.each do |line|
      order.order_items.build(product: line.product, quantity: line.quantity, unit_price: line.unit_price)
    end
    order.total = order.subtotal + order.tax_total
    order
  end

  def gst_amount
    (subtotal * gst_rate).round(2)
  end

  def pst_amount
    (subtotal * pst_rate).round(2)
  end

  def hst_amount
    (subtotal * hst_rate).round(2)
  end

  def tax_total
    gst_amount + pst_amount + hst_amount
  end
end