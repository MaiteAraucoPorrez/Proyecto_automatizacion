class InventoryPage < BasePage
  TITLE        = '[data-test="title"]'.freeze
  ITEM         = '.inventory_item'.freeze
  ITEM_NAME    = '.inventory_item_name'.freeze
  ITEM_PRICE   = '.inventory_item_price'.freeze
  SORT         = '[data-test="product-sort-container"]'.freeze
  MENU_BUTTON  = '#react-burger-menu-btn'.freeze
  IMAGE        = '.inventory_item img'.freeze

  def displayed?
    has_css?(TITLE, text: 'Products')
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

  # Selecciona el orden y, si el navegador muestra un alert, lo acepta y devuelve su texto (nil si no hubo)
  def sort_by_capturing_alert(option_text)
    page.accept_alert(wait: 3) { sort_by(option_text) }
  rescue Capybara::ModalNotFound
    nil
  end

  def open_menu
    find(MENU_BUTTON).click
  end

  # XPath: busca la tarjeta del producto por su nombre y revisa el texto de su boton ("Add to cart" o "Remove")
  def product_shows_button?(product_name, button)
    has_xpath?("//div[contains(concat(' ',normalize-space(@class),' '),' inventory_item ')]" \
               "[.//div[contains(@class,'inventory_item_name')][normalize-space()='#{product_name}']]" \
               "//button[normalize-space()='#{button}']")
  end

  def image_sources
    all(IMAGE).map { |img| img[:src].to_s }
  end

  def open_details(product_name)
    find(ITEM, text: product_name).find(ITEM_NAME).click
  end

  # Nombres de producto tal como los ve el usuario en pantalla (texto visible). No depende de las clases
  # del catalogo, asi sirve tambien en vistas como Dynamic Catalog > Lazy Load.
  def listed_product_names
    visible_text = page.evaluate_script('document.body.innerText').to_s
    visible_text.split("\n").map(&:strip).select { |line| line.match?(/\A(Sauce Labs|Test\.allTheThings)/) }
  end

  # XPath por texto: el menu lateral de Dynamic Catalog se despliega al hacer clic en su titulo
  def expand_menu_section(text)
    find(:xpath, menu_text_xpath(text), match: :first).click
  end

  def click_menu_item(text)
    find(:xpath, menu_text_xpath(text), match: :first).click
  end

  def menu_text_xpath(text)
    "//*[self::a or self::button or self::li or self::span or self::div][normalize-space(text())='#{text}']"
  end
end
