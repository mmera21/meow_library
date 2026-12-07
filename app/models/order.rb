class Order < ApplicationRecord
  STATUSES = %w[pending paid shipped].freeze
  RATE_RANGE = { greater_than_or_equal_to: 0, less_than: 1 }.freeze

  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :subtotal, :total, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :gst_rate, :pst_rate, :hst_rate, presence: true, numericality: RATE_RANGE
  validates :shipping_address, presence: true

  # Copies prices and tax rates as they are right now, so later changes never touch this order.
  def self.build_from_cart(user, cart)
    order = user.orders.build(status: "pending", shipping_address: user.shipping_address_line)
    order.copy_tax_rates_from(user.province)
    order.add_lines_from(cart)
    order
  end

  def copy_tax_rates_from(province)
    self.gst_rate = province.gst_rate
    self.pst_rate = province.pst_rate
    self.hst_rate = province.hst_rate
  end

  def add_lines_from(cart)
    cart.lines.each do |line|
      order_items.build(product: line.product, quantity: line.quantity, unit_price: line.unit_price)
    end
    self.subtotal = cart.subtotal
    self.total = subtotal + tax_total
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

  def pending?
    status == "pending"
  end

  def mark_paid!(stripe_session)
    self.stripe_payment_id = stripe_session.payment_intent
    self.stripe_customer_id = stripe_session.customer
    update!(status: "paid")
  end
end
