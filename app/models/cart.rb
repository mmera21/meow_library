# A shopping cart stored in the session as { "product_id" => quantity }.
class Cart
  MAX_QUANTITY = 99

  Line = Struct.new(:product, :quantity) do
    def unit_price
      product.current_price
    end

    def total
      unit_price * quantity
    end
  end

  def initialize(session)
    @session = session
    @session[:cart] ||= {}
  end

  def add(product_id, quantity = 1)
    key = product_id.to_s
    items[key] = clamp(items.fetch(key, 0) + quantity.to_i)
  end

  def update(product_id, quantity)
    items[product_id.to_s] = clamp(quantity)
  end

  def remove(product_id)
    items.delete(product_id.to_s)
  end

  delegate :clear, to: :items

  def lines
    products = Product.with_attached_image.where(id: items.keys).index_by do |product|
      product.id.to_s
    end
    items.filter_map { |id, quantity| Line.new(products[id], quantity) if products[id] }
  end

  def count
    items.values.sum
  end

  delegate :empty?, to: :items

  def subtotal
    lines.sum(&:total)
  end

  private

  def items
    @session[:cart]
  end

  def clamp(quantity)
    quantity.to_i.clamp(1, MAX_QUANTITY)
  end
end
