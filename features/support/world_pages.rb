# Expone los Page Objects y el estado del escenario a todos los steps
module WorldPages
  def base_page;           @base_page           ||= BasePage.new;          end
  def login_page;          @login_page          ||= LoginPage.new;         end
  def inventory_page;      @inventory_page      ||= InventoryPage.new;     end
  def product_detail_page; @product_detail_page ||= ProductDetailPage.new; end
  def cart_page;           @cart_page           ||= CartPage.new;          end
  def checkout_page;       @checkout_page       ||= CheckoutPage.new;      end
  def saucelabs_page;      @saucelabs_page      ||= SauceLabsPage.new;     end

  # Productos que el escenario ha agregado al carrito (para calcular totales esperados)
  def selected_products
    @selected_products ||= []
  end
end
