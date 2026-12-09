class BasePage
  include Capybara::DSL

  CART_LINK    = '.shopping_cart_link'.freeze
  CART_BADGE   = '.shopping_cart_badge'.freeze
  MENU_BUTTON  = '#react-burger-menu-btn'.freeze
  PRODUCT_CARD = '.inventory_item, .cart_item'.freeze

  # Momento del ultimo clic en un boton: el clic de Selenium espera a que cargue la pagina,
  # asi que el tiempo de carga se mide desde aqui y no desde el paso siguiente
  class << self
    attr_accessor :last_click_at
  end

  def open_cart
    find(CART_LINK).click
  end

  def cart_count
    all(CART_BADGE, minimum: 0).first&.text.to_i
  end

  # has_no_css? termina en cuanto el contador desaparece; has_css? negado esperaria los 10 s completos
  def cart_empty?
    has_no_css?(CART_BADGE)
  end

  def cart_link_displayed?
    has_css?(CART_LINK)
  end

  def menu_button_displayed?
    has_css?(MENU_BUTTON)
  end

  def type_in_field(label, text)
    fill_in label, with: text
  end

  def click_button_named(label)
    BasePage.last_click_at = Time.now
    click_button label, exact: true
  end

  def click_link_named(label)
    click_link label, exact: true
  end

  def click_product_button(product, button)
    find(PRODUCT_CARD, text: product).click_button(button)
  end

  def field_value(label)
    find_field(label).value
  end

  def field_displayed?(label)
    has_field?(label)
  end

  def button_displayed?(label)
    has_button?(label)
  end

  def text_displayed?(text, wait: Capybara.default_max_wait_time)
    has_text?(text, wait: wait)
  end

  def at_path?(path, wait: Capybara.default_max_wait_time)
    has_current_path?(path, wait: wait)
  end

  def scroll_to_bottom
    page.execute_script('window.scrollTo(0, document.body.scrollHeight)')
  end

  def open_menu
    find(MENU_BUTTON).click
  end

  def expand_menu_section(text)
    find(:xpath, menu_text_xpath(text), match: :first).click
  end

  def click_menu_item(text)
    find(:xpath, menu_text_xpath(text), match: :first).click
  end

  def current_tab
    current_window
  end

  def open_new_tab_at(path)
    tab = open_new_window
    within_window(tab) { visit path }
    tab
  end

  def switch_to_tab(tab)
    switch_to_window(tab)
  end

  private

  def menu_text_xpath(text)
    "//*[self::a or self::button or self::li or self::span or self::div][normalize-space(text())='#{text}']"
  end
end
