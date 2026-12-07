class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  before_action :configure_permitted_parameters, if: :devise_controller?
  helper_method :current_cart

  protected

  def current_cart
    @current_cart ||= Cart.new(session)
  end

  def configure_permitted_parameters
    address_fields = %i[address city postal_code province_id]
    devise_parameter_sanitizer.permit(:sign_up, keys: address_fields)
    devise_parameter_sanitizer.permit(:account_update, keys: address_fields)
  end
end
