class InventoryPage < BasePage
  TITLE        = '[data-test="title"]'.freeze
  ITEM         = '.inventory_item'.freeze
  ITEM_NAME    = '.inventory_item_name'.freeze
  ITEM_PRICE   = '.inventory_item_price'.freeze
  SORT         = '[data-test="product-sort-container"]'.freeze
  MENU_BUTTON  = '#react-burger-menu-btn'.freeze
  LOGOUT_LINK  = '#logout_sidebar_link'.freeze
  RESET_LINK   = '#reset_sidebar_link'.freeze
  ABOUT_LINK   = '#about_sidebar_link'.freeze
  IMAGE        = '.inventory_item img'.freeze

  def displayed?
    has_css?(TITLE, text: 'Products')
  end

  def add_to_cart(product_name)
    find(ITEM, text: product_name).click_button('Add to cart')
  end

  # Hash { "Nombre" => "$precio" } con lo que muestra la UI
  def products
    all(ITEM).each_with_object({}) do |item, hash|
      hash[item.find(ITEM_NAME).text] = item.find(ITEM_PRICE).text
    end
  end

  # Listas en el orden en que se muestran en pantalla
  def product_names
    all(ITEM).map { |item| item.find(ITEM_NAME).text }
  end

  def product_prices
    all(ITEM).map { |item| item.find(ITEM_PRICE).text }
  end

  def sort_by(option_text)
    find(SORT).select(option_text)
  end

  def logout
    find(MENU_BUTTON).click
    find(LOGOUT_LINK).click
  end

  def open_menu
    find(MENU_BUTTON).click
  end

  def reset_app_state
    open_menu
    find(RESET_LINK).click
  end

  # Texto del boton que muestra un producto ("Add to cart" o "Remove")
  def product_shows_button?(product_name, button)
    find(ITEM, text: product_name).has_button?(button)
  end

  def image_sources
    all(IMAGE).map { |img| img[:src].to_s }
  end

  def open_details(product_name)
    find(ITEM, text: product_name).find(ITEM_NAME).click
  end

  # Selecciona el orden y, si el navegador muestra un alert, lo acepta y devuelve su texto (nil si no hubo)
  def sort_by_capturing_alert(option_text)
    page.accept_alert(wait: 3) { sort_by(option_text) }
  rescue Capybara::ModalNotFound
    nil
  end

  def about_link_href
    open_menu
    find(ABOUT_LINK, visible: :all)[:href].to_s
  end
end
