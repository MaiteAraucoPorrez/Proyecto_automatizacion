class CheckoutPage < BasePage
  INFORMATION_PATH = '/checkout-step-one.html'.freeze
  COMPLETE_PATH    = '/checkout-complete.html'.freeze
  TITLE            = '[data-test="title"]'.freeze
  ERROR_MESSAGE    = '[data-test="error"]'.freeze
  COMPLETE_HEADER  = '.complete-header'.freeze
  COMPLETE_TEXT    = '.complete-text'.freeze
  THANK_YOU        = 'Thank you for your order!'.freeze

  def displayed?(title)
    has_css?(TITLE, text: title)
  end

  def error_text
    find(ERROR_MESSAGE).text
  end

  def error_displayed?
    has_css?(ERROR_MESSAGE)
  end

  def error_shown_with?(message)
    has_css?(ERROR_MESSAGE, text: message)
  end

  def information_form_displayed?
    at_path?(INFORMATION_PATH) && %w[First\ Name Last\ Name Zip/Postal\ Code].all? { |label| field_displayed?(label) }
  end

  def overview_details_displayed?
    text_displayed?('Payment Information') && text_displayed?('Shipping Information') &&
      button_displayed?('Finish') && button_displayed?('Cancel')
  end

  def order_confirmed?
    has_css?(COMPLETE_HEADER, wait: 2)
  end

  def complete_message
    find(COMPLETE_HEADER).text
  end

  def confirmation_screen_displayed?
    displayed?('Checkout: Complete!') && has_css?(COMPLETE_TEXT) && button_displayed?('Back Home')
  end

  def thank_you_shown?
    text_displayed?(THANK_YOU, wait: 0)
  end

  def at_confirmation_path?
    at_path?(COMPLETE_PATH, wait: 0)
  end

  def overview_product_names
    all('.cart_item .inventory_item_name').map(&:text)
  end

  def summary
    {
      subtotal: find('.summary_subtotal_label').text,                                  # CSS
      tax:      find('.summary_tax_label').text,                                       # CSS
      total:    find(:xpath, "//div[contains(@class,'summary_total_label')]").text     # XPath
    }
  end
end
