When('I scroll down to the last product') do
  inventory_page.scroll_to_last_product
end

When('I click {string} on the product {string}') do |button, product|
  base_page.click_product_button(product, button)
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

Then('I should see the following products with their prices:') do |table|
  shown = inventory_page.products
  expect(shown.size).to eq(table.hashes.size)
  table.hashes.each do |row|
    expect(shown).to include(row['Product'] => row['Price'])
  end
end

Then('the product prices match the prices defined for testing') do
  TestData::PRODUCTS.each do |name, price|
    expect(inventory_page.products[name]).to eq("$#{price}")
  end
end

Then('the sort dropdown shows {string}') do |option|
  expect(inventory_page.active_sort_option).to eq(option)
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

Then('every product shows its own picture') do
  pictures = inventory_page.product_pictures
  expect(pictures).not_to be_empty
  wrong = TestData::PRODUCTS.keys.reject { |name| TestData.picture_matches?(name, pictures[name]) }
  detail = wrong.map { |name| "#{name} muestra #{TestData.picture_description(pictures[name])}" }
  expect(wrong).to be_empty, "Productos con la foto equivocada o sin foto: #{detail.join('; ')}"
  expect(inventory_page.products_with_unloaded_picture).to be_empty
end

Then('the product details show {string} with the price {string}') do |name, price|
  expect(product_detail_page).to be_displayed
  expect(product_detail_page.name).to eq(name)
  expect(product_detail_page.price).to eq(price)
  expect(product_detail_page.description).not_to be_empty
  expect(TestData.picture_matches?(name, product_detail_page.picture_source)).to be(true),
         "La foto del detalle no es la de #{name}: #{TestData.picture_description(product_detail_page.picture_source)}"
  expect(product_detail_page.picture_loaded?).to be(true)
  expect(product_detail_page.back_button_displayed?).to be(true)
  expect(product_detail_page.cart_action_displayed?).to be(true)
end

Then('no error alert was shown') do
  expect(@alert_text).to be_nil, "El navegador mostro un alert: #{@alert_text}"
end

# About debe llevar a la pagina principal de Sauce Labs (con problem_user termina en /error/404)
Then('I should be on the Sauce Labs home page') do
  expect(saucelabs_page).to be_displayed
  expect(saucelabs_page.title).not_to be_empty
  expect(saucelabs_page.content_loaded?).to be(true)
  expect(saucelabs_page.shows_not_found?).to be(false)
end

When('I expand the {string} section of the side menu') do |section|
  base_page.expand_menu_section(section)
end

When('I click {string} in the side menu') do |option|
  base_page.click_menu_item(option)
end

When('I scroll down {int} times') do |times|
  inventory_page.scroll_down(times)
end

Then('no product is shown more than once') do
  names = inventory_page.listed_product_names
  # Si no se ve ningun producto, la verificacion no tiene sentido: falla en vez de pasar en vacio
  expect(names).not_to be_empty, 'No se encontro ningun producto en la lista (revisar los selectores de la vista)'
  repeated = names.group_by { |name| name }.select { |_, list| list.size > 1 }.map { |name, list| "#{name} (x#{list.size})" }
  expect(repeated).to be_empty, "Productos repetidos en la lista: #{repeated.join(', ')}"
end
