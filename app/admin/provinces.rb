ActiveAdmin.register Province do
  permit_params :gst_rate, :pst_rate, :hst_rate
  actions :all, except: %i[new destroy]
  config.filters = false
  config.sort_order = "name_asc"

  index do
    column :name
    column :code
    column("GST") { |province| number_to_percentage(province.gst_rate * 100, strip_insignificant_zeros: true) }
    column("PST") { |province| number_to_percentage(province.pst_rate * 100, strip_insignificant_zeros: true) }
    column("HST") { |province| number_to_percentage(province.hst_rate * 100, strip_insignificant_zeros: true) }
    actions
  end

  form do |f|
    f.semantic_errors
    f.inputs "Tax rates as decimals (0.05 means 5%)" do
      f.input :gst_rate, min: 0, max: 0.99999, step: 0.00001
      f.input :pst_rate, min: 0, max: 0.99999, step: 0.00001
      f.input :hst_rate, min: 0, max: 0.99999, step: 0.00001
    end
    f.actions
  end
end