# Pagina de detalle de un producto (se abre al hacer clic en su nombre)
class ProductDetailPage < BasePage
  PATH_PATTERN = %r{/inventory-item\.html}.freeze
  NAME         = '[data-test="inventory-item-name"]'.freeze
  PRICE        = '[data-test="inventory-item-price"]'.freeze
  DESCRIPTION  = '[data-test="inventory-item-desc"]'.freeze
  IMAGE        = '.inventory_details_img'.freeze
  CART_ACTION  = 'button[data-test^="add-to-cart"], button[data-test^="remove"]'.freeze

  def displayed?
    at_path?(PATH_PATTERN)
  end

  def name
    find(NAME).text
  end

  def price
    find(PRICE).text
  end

  def description
    find(DESCRIPTION).text
  end

  def image_displayed?
    has_css?(IMAGE)
  end

  def back_button_displayed?
    button_displayed?('Back to products')
  end

  def cart_action_displayed?
    has_css?(CART_ACTION)
  end
end
