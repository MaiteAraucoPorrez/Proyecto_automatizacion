class InventoryPage < BasePage
  PATH         = '/inventory.html'.freeze
  TITLE        = '[data-test="title"]'.freeze
  ITEM         = '.inventory_item'.freeze
  ITEM_NAME    = '.inventory_item_name'.freeze
  ITEM_PRICE   = '.inventory_item_price'.freeze
  SORT         = '[data-test="product-sort-container"]'.freeze
  ACTIVE_SORT  = '[data-test="active-option"]'.freeze
  IMAGE        = 'img'.freeze

  def displayed?(wait: Capybara.default_max_wait_time)
    has_css?(TITLE, text: 'Products', wait: wait)
  end

  def seconds_until_displayed
    return nil unless displayed?

    Time.now - BasePage.last_click_at
  end

  def at_products_path?
    at_path?(PATH)
  end

  def open_saved_link
    visit PATH
  end

  def no_products_displayed?
    has_no_css?(ITEM)
  end

  def products
    all(ITEM).each_with_object({}) do |item, hash|
      hash[item.find(ITEM_NAME).text] = item.find(ITEM_PRICE).text
    end
  end

  def product_names
    all(ITEM).map { |item| item.find(ITEM_NAME).text }
  end

  def product_prices
    all(ITEM).map { |item| item.find(ITEM_PRICE).text }
  end

  def sort_by(option_text)
    find(SORT).select(option_text)
  end

  def active_sort_option
    find(ACTIVE_SORT).text
  end

  def sort_by_capturing_alert(option_text)
    page.accept_alert(wait: 3) { sort_by(option_text) }
  rescue Capybara::ModalNotFound
    nil
  end

  def product_shows_button?(product_name, button)
    has_xpath?("//div[contains(concat(' ',normalize-space(@class),' '),' inventory_item ')]" \
               "[.//div[contains(@class,'inventory_item_name')][normalize-space()='#{product_name}']]" \
               "//button[normalize-space()='#{button}']")
  end

  def scroll_to_last_product
    scroll_to_bottom
    sleep 1 if ENV['VIDEO']
  end

  def product_pictures
    all(ITEM).each_with_object({}) do |item, hash|
      hash[item.find(ITEM_NAME).text] = item.all(IMAGE, minimum: 0).first&.[](:src).to_s
    end
  end

  def products_with_unloaded_picture
    all(ITEM).reject do |item|
      item.all(IMAGE, minimum: 0).first&.evaluate_script('this.complete && this.naturalWidth > 0')
    end.map { |item| item.find(ITEM_NAME).text }
  end

  def open_details(product_name)
    find(ITEM, text: product_name).find(ITEM_NAME).click
  end

  def scroll_down(times)
    times.times do
      scroll_to_bottom
      sleep 1 # da tiempo a que la carga diferida agregue productos
    end
  end

  # Lee el texto visible, no las clases: sirve tambien en Dynamic Catalog > Lazy Load
  def listed_product_names
    visible_text = page.evaluate_script('document.body.innerText').to_s
    visible_text.split("\n").map(&:strip).select { |line| line.match?(/\A(Sauce Labs|Test\.allTheThings)/) }
  end
end
