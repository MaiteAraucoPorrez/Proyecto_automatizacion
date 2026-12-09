# Sitio externo de Sauce Labs al que lleva el enlace "About" del menu
class SauceLabsPage < BasePage
  HOME = %r{\Ahttps://saucelabs\.com/?\z}.freeze

  def displayed?
    has_current_path?(HOME, url: true, wait: 8)
  end

  def title
    page.title.to_s
  end

  def content_loaded?
    has_css?('body *')
  end

  def shows_not_found?
    has_text?('404', wait: 0)
  end
end
