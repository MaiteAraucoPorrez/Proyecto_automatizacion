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

# Si ordena por precio se comparan los precios: los productos con igual precio pueden salir en cualquier orden.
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
  expect(page).to have_current_path(%r{/inventory-item\.html})
  expect(find('[data-test="inventory-item-name"]').text).to eq(name)
  expect(find('[data-test="inventory-item-price"]').text).to eq(price)
  expect(find('[data-test="inventory-item-desc"]').text).not_to be_empty
  expect(page).to have_css('.inventory_details_img')
  expect(page).to have_button('Back to products')
  expect(page).to have_css('button[data-test^="add-to-cart"], button[data-test^="remove"]')
end

Then('no error alert was shown') do
  expect(@alert_text).to be_nil, "El navegador mostro un alert: #{@alert_text}"
end

# About debe llevar a la pagina principal de Sauce Labs (con problem_user termina en /error/404)
Then('I should be on the Sauce Labs home page') do
  expect(page).to have_current_path(%r{\Ahttps://saucelabs\.com/?\z}, url: true, wait: 8)
  expect(page.title).not_to be_empty
  expect(page).to have_css('body *', minimum: 1)
  expect(page).to have_no_text('404')
end

# BUG-023: Dynamic Catalog > Lazy Load
When('I expand the {string} section of the side menu') do |section|
  inventory_page.expand_menu_section(section)
end

When('I click {string} in the side menu') do |option|
  inventory_page.click_menu_item(option)
end

When('I scroll down {int} times') do |times|
  times.times do
    page.execute_script('window.scrollTo(0, document.body.scrollHeight)')
    sleep 1 # da tiempo a que la carga diferida agregue productos
  end
end

Then('no product is shown more than once') do
  names = inventory_page.listed_product_names
  # Si no se ve ningun producto, la verificacion no tiene sentido: falla en vez de pasar en vacio
  expect(names).not_to be_empty, 'No se encontro ningun producto en la lista (revisar los selectores de la vista)'
  repeated = names.group_by { |name| name }.select { |_, list| list.size > 1 }.map { |name, list| "#{name} (x#{list.size})" }
  expect(repeated).to be_empty, "Productos repetidos en la lista: #{repeated.join(', ')}"
end
