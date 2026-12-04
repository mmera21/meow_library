class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_items_in_cart, only: %i[new create update_address]

  def index
    @orders = current_user.orders.includes(order_items: :product).order(created_at: :desc)
  end

  def show
    @order = current_user.orders.includes(order_items: :product).find(params[:id])
  end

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
    unless current_user.checkout_ready?
      redirect_to new_order_path, alert: "Add your shipping address before placing the order."
      return
    end

    @order = Order.build_from_cart(current_user, current_cart)

    if @order.save
      current_cart.clear
      redirect_to order_path(@order), notice: "Thank you! Order ##{@order.id} was placed."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def require_items_in_cart
    return unless current_cart.empty?

    redirect_to cart_path, alert: "Your cart is empty. Add a book before checking out."
  end

  def address_params
    params.require(:user).permit(:address, :city, :postal_code, :province_id)
  end
end