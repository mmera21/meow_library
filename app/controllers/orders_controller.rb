class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_items_in_cart, only: %i[new create update_address]
  before_action :require_shipping_address, only: :create
  before_action :set_order, only: %i[show pay success]

  def index
    @orders = current_user.orders.includes(order_items: :product).order(created_at: :desc)
  end

  def show; end

  def new
    @order = Order.build_from_cart(current_user, current_cart) if current_user.checkout_ready?
  end

  def update_address
    current_user.assign_attributes(address_params)

    if current_user.save(context: :checkout)
      redirect_to new_order_path, notice: "Shipping address saved. Review your order below."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def create
    @order = Order.build_from_cart(current_user, current_cart)

    if @order.save
      current_cart.clear
      redirect_to_stripe(@order)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def pay
    unless @order.pending?
      return redirect_to(order_path(@order),
                         notice: "This order is already paid.")
    end

    redirect_to_stripe(@order)
  end

  def success
    session = Stripe::Checkout::Session.retrieve(params[:session_id])

    if session.payment_status == "paid" && session.client_reference_id == @order.id.to_s
      @order.mark_paid!(session)
      redirect_to order_path(@order), notice: "Payment received. Thank you for your order!"
    else
      redirect_to order_path(@order), alert: "We could not confirm your payment. Please try again."
    end
  end

  private

  def set_order
    @order = current_user.orders.includes(order_items: :product).find(params[:id])
  end

  def redirect_to_stripe(order)
    session = StripeCheckout.new(order).create_session(
      success_url: "#{success_order_url(order)}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url:  order_url(order)
    )
    redirect_to session.url, allow_other_host: true, status: :see_other
  end

  def require_items_in_cart
    return unless current_cart.empty?

    redirect_to cart_path, alert: "Your cart is empty. Add a book before checking out."
  end

  def require_shipping_address
    return if current_user.checkout_ready?

    redirect_to new_order_path, alert: "Add your shipping address before placing the order."
  end

  def address_params
    params.require(:user).permit(:address, :city, :postal_code, :province_id)
  end
end
