class CheckoutPage < BasePage
  TITLE           = '[data-test="title"]'.freeze
  ERROR_MESSAGE   = '[data-test="error"]'.freeze
  COMPLETE_HEADER = '.complete-header'.freeze

  def displayed?(title)
    has_css?(TITLE, text: title)
  end

  def error_text
    find(ERROR_MESSAGE).text
  end

  def error_displayed?
    has_css?(ERROR_MESSAGE)
  end

  def order_confirmed?
    has_css?(COMPLETE_HEADER, wait: 2)
  end

  def complete_message
    find(COMPLETE_HEADER).text
  end

  # Productos listados en la pantalla "Overview"
  def overview_product_names
    all('.cart_item .inventory_item_name').map(&:text)
  end

  # Resumen del pedido tal como lo muestra la UI.
  # Se usan los dos tipos de selector vistos en clase: CSS y XPath.
  def summary
    {
      subtotal: find('.summary_subtotal_label').text,                                  # CSS
      tax:      find('.summary_tax_label').text,                                       # CSS
      total:    find(:xpath, "//div[contains(@class,'summary_total_label')]").text     # XPath
    }
  end
end
