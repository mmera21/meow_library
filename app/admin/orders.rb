ActiveAdmin.register Order do
  permit_params :status
  actions :index, :show, :edit, :update
  config.filters = false

  scope :all, default: true
  scope("Pending") { |orders| orders.where(status: "pending") }
  scope("Paid") { |orders| orders.where(status: "paid") }
  scope("Shipped") { |orders| orders.where(status: "shipped") }

  index do
    id_column
    column :user
    column(:status) { |order| status_tag order.status }
    column(:total) { |order| number_to_currency(order.total) }
    column :stripe_payment_id
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :user
      row(:status) { |order| status_tag order.status }
      row :shipping_address
      row(:subtotal) { |order| number_to_currency(order.subtotal) }
      row(:taxes) { |order| number_to_currency(order.tax_total) }
      row(:total) { |order| number_to_currency(order.total) }
      row :stripe_payment_id
      row :stripe_customer_id
      row :created_at
    end

    panel "Books" do
      table_for order.order_items do
        column(:book) { |item| item.product.title }
        column :quantity
        column(:unit_price) { |item| number_to_currency(item.unit_price) }
      end
    end
  end

  form do |f|
    f.inputs "Order status" do
      f.input :status, as: :select, collection: Order::STATUSES, include_blank: false
    end
    f.actions
  end
end