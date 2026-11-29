class CartPage < BasePage
  TITLE      = '[data-test="title"]'.freeze
  ITEM       = '.cart_item'.freeze
  ITEM_NAME  = '.inventory_item_name'.freeze

  def displayed?
    has_css?(TITLE, text: 'Your Cart')
  end

  def product_names
    all(ITEM).map { |item| item.find(ITEM_NAME).text }
  end

  # XPath: de la fila del carrito que contiene el nombre del producto, toma su precio
  def product_price(name)
    find(:xpath, "//div[contains(@class,'cart_item')][.//div[contains(@class,'inventory_item_name')][normalize-space()='#{name}']]" \
                 "//div[contains(@class,'inventory_item_price')]").text
  end

  # La cantidad es editable cuando se muestra como campo de texto/numero y no como texto fijo
  def quantity_editable?(name)
    find(ITEM, text: name).has_css?('input')
  end
end
