class LoginPage < BasePage
  LOGIN_BUTTON   = '#login-button'.freeze
  ERROR_MESSAGE  = '[data-test="error"]'.freeze

  def load
    visit '/'
  end

  def displayed?
    has_css?(LOGIN_BUTTON)
  end

  def form_displayed?
    displayed? && field_displayed?('Username') && field_displayed?('Password')
  end

  def shown_without_session?
    form_displayed? && has_no_css?(InventoryPage::ITEM)
  end

  def error_text
    find(ERROR_MESSAGE).text
  end
end
