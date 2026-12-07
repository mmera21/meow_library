# Builds a Stripe Checkout session (test mode) with the order's books and taxes.
class StripeCheckout
  TAX_NAMES = %w[GST PST HST].freeze

  def initialize(order)
    @order = order
  end

  def create_session(success_url:, cancel_url:)
    Stripe::Checkout::Session.create(
      mode:                "payment",
      customer_email:      @order.user.email,
      customer_creation:   "always",
      client_reference_id: @order.id.to_s,
      line_items:          book_lines + tax_lines,
      success_url:         success_url,
      cancel_url:          cancel_url
    )
  end

  private

  def book_lines
    @order.order_items.map { |item| line(item.product.title, item.unit_price, item.quantity) }
  end

  def tax_lines
    amounts = TAX_NAMES.zip([@order.gst_amount, @order.pst_amount, @order.hst_amount])
    amounts.select { |_name, amount| amount.positive? }.map { |name, amount| line(name, amount, 1) }
  end

  def line(name, amount, quantity)
    price_data = { currency: "cad", unit_amount: (amount * 100).round }
    price_data[:product_data] = { name: name }
    { price_data: price_data, quantity: quantity }
  end
end
