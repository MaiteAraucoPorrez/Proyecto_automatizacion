class CartPage < BasePage
  PATH        = '/cart.html'.freeze
  TITLE       = '[data-test="title"]'.freeze
  ITEM        = '.cart_item'.freeze
  ITEM_NAME   = '.inventory_item_name'.freeze
  ITEM_PRICE  = '.inventory_item_price'.freeze

  def displayed?
    has_css?(TITLE, text: 'Your Cart')
  end

  def at_cart_path?
    at_path?(PATH)
  end

  def product_names
    all(ITEM).map { |item| item.find(ITEM_NAME).text }
  end

  def prices_count
    all(ITEM_PRICE).size
  end

  def shows_remove_buttons?(count)
    has_button?('Remove', count: count)
  end

  def continue_options_displayed?
    button_displayed?('Continue Shopping') && button_displayed?('Checkout')
  end

  def product_price(name)
    find(:xpath, "//div[contains(@class,'cart_item')][.//div[contains(@class,'inventory_item_name')][normalize-space()='#{name}']]" \
                 "//div[contains(@class,'inventory_item_price')]").text
  end

  def quantity_editable?(name)
    find(ITEM, text: name).has_css?('input', wait: 2)
  end
end
