When('I view the products page') do
  expect(inventory_page).to be_displayed
end

When('I scroll down to the last product') do
  page.execute_script('window.scrollTo(0, document.body.scrollHeight)')
  sleep 1 if ENV['VIDEO'] # pausa para que el video muestre el producto
end

# Generico: sirve para "Add to cart" y "Remove", en el catalogo y en el carrito
When('I click {string} on the product {string}') do |button, product|
  find('.inventory_item, .cart_item', text: product).click_button(button)
  selected_products << product if button == 'Add to cart'
  selected_products.delete(product) if button == 'Remove'
end

When('I select {string} in the sort dropdown') do |option|
  inventory_page.sort_by(option)
end

When('I select {string} in the sort dropdown accepting any browser alert') do |option|
  @alert_text = inventory_page.sort_by_capturing_alert(option)
end

When('I click on the name of the product {string}') do |product|
  inventory_page.open_details(product)
end

# Itera la tabla fila por fila y compara cada producto con lo mostrado en la UI
Then('I should see the following products with their prices:') do |table|
  shown = inventory_page.products
  expect(shown.size).to eq(table.hashes.size)
  table.hashes.each do |row|
    expect(shown).to include(row['Product'] => row['Price'])
  end
end

# Compara los precios de la UI contra los datos de prueba definidos en TestData
Then('the product prices match the prices defined for testing') do
  TestData::PRODUCTS.each do |name, price|
    expect(inventory_page.products[name]).to eq("$#{price}")
  end
end

# Valida el orden segun el criterio elegido. Si ordena por precio se comparan los
# precios (los productos con igual precio pueden salir en cualquier orden).
Then('the products are sorted by {string}') do |option|
  if option.start_with?('Name')
    expect(inventory_page.product_names).to eq(TestData.sorted_names(option))
  else
    expect(inventory_page.product_prices).to eq(TestData.sorted_prices(option))
  end
end

Then('the product {string} shows the {string} button') do |product, button|
  expect(inventory_page.product_shows_button?(product, button)).to be(true)
end

Then('the product catalog shows the product {string}') do |name|
  expect(inventory_page.product_names).to include(name)
end

# Imagen de error de SauceDemo (sl-404) mostrada en lugar de la foto del producto
Then('no product shows the error image') do
  broken = inventory_page.image_sources.select { |src| src.include?('sl-404') }
  expect(broken.size).to eq(0), "#{broken.size} producto(s) muestran la imagen de error sl-404"
end

Then('the product details show {string} with the price {string}') do |name, price|
  expect(find('[data-test="inventory-item-name"]').text).to eq(name)
  expect(find('[data-test="inventory-item-price"]').text).to eq(price)
end

Then('no error alert was shown') do
  expect(@alert_text).to be_nil, "El navegador mostro un alert: #{@alert_text}"
end

# About debe llevar a la pagina principal de Sauce Labs (con problem_user termina en /error/404)
Then('I should be on the Sauce Labs home page') do
  expect(page).to have_current_path(%r{\Ahttps://saucelabs\.com/?\z}, url: true, wait: 8)
end
