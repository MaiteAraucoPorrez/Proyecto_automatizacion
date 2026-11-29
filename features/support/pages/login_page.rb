class LoginPage < BasePage
  LOGIN_BUTTON   = '#login-button'.freeze
  ERROR_MESSAGE  = '[data-test="error"]'.freeze

  def load
    visit '/'
  end

  def displayed?
    has_css?(LOGIN_BUTTON)
  end

  def error_text
    find(ERROR_MESSAGE).text
  end
end
