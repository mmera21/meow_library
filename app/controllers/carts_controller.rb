class CartsController < ApplicationController
  def show
    @lines = current_cart.lines
  end
end
