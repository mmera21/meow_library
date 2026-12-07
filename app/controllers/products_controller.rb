class ProductsController < ApplicationController
  PER_PAGE = 12

  FILTERS = {
    "sale"    => { scope: :discounted, label: "On sale" },
    "new"     => { scope: :new_arrivals, label: "New arrivals" },
    "updated" => { scope: :recently_updated, label: "Recently updated" }
  }.freeze

  def index
    @filter = params[:filter] if FILTERS.key?(params[:filter])
    @heading = FILTERS.dig(@filter, :label) || "All books"

    products = Product.with_attached_image.order(:title)
    products = products.public_send(FILTERS[@filter][:scope]) if @filter
    @products = products.page(params[:page]).per(PER_PAGE)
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
