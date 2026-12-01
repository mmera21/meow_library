class ProductsController < ApplicationController
  PER_PAGE = 12

  def index
    @products = Product.with_attached_image.order(:title).page(params[:page]).per(PER_PAGE)
  end

  def show
    @product = Product.includes(:categories).find(params[:id])
  end

  def search
    @keyword = params[:keyword].to_s.strip
    @category = Category.find_by(id: params[:category_id])
    @products = Product.keyword_search(@keyword, @category&.id)
                       .with_attached_image.order(:title)
                       .page(params[:page]).per(PER_PAGE)
  end
end