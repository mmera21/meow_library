class CartItemsController < ApplicationController
  def create
    product = Product.find(params[:product_id])
    current_cart.add(product.id, params.fetch(:quantity, 1))
    redirect_back fallback_location: cart_path,
                  notice:            "\"#{product.title}\" was added to your cart."
  end

  def update
    product = Product.find(params[:id])
    quantity = params[:quantity].to_i

    if quantity.positive?
      current_cart.update(product.id, quantity)
      redirect_to cart_path, notice: "Quantity of \"#{product.title}\" updated to #{quantity}."
    else
      redirect_to cart_path,
                  alert: "Quantity must be at least 1. Use Remove to take a book out of your cart."
    end
  end

  def destroy
    product = Product.find(params[:id])
    current_cart.remove(product.id)
    redirect_to cart_path, notice: "\"#{product.title}\" was removed from your cart."
  end
end
