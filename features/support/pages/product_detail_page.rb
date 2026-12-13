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

  def picture_source
    has_css?(IMAGE) ? find(IMAGE)[:src].to_s : ''
  end

  def picture_loaded?
    has_css?(IMAGE) && find(IMAGE).evaluate_script('this.complete && this.naturalWidth > 0')
  end

  def back_button_displayed?
    button_displayed?('Back to products')
  end

  def cart_action_displayed?
    has_css?(CART_ACTION)
  end
end
