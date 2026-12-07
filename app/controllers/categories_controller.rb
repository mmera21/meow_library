class CategoriesController < ApplicationController
  def show
    @category = Category.find(params[:id])
    @products = @category.products.with_attached_image.order(:title)
                         .page(params[:page]).per(ProductsController::PER_PAGE)
  end
end
