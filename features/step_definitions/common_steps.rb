# Pasos GENERICOS y de bajo nivel (estilo imperativo): sirven para cualquier pantalla del sitio.
# Las palabras Given/When/Then del .rb son solo convencion: Cucumber enlaza cada paso por su texto.

# ---- Given: estado inicial ----
Given('I am on the SauceDemo login page') do
  login_page.load
  expect(login_page).to be_displayed
end

# ---- When: acciones del usuario sobre la interfaz ----
When('I type {string} in the {string} field') do |text, field|
  fill_in field, with: text # el campo se ubica por su placeholder (ej. "Username", "First Name")
end

When('I click the {string} button') do |button|
  click_button button, exact: true
end

When('I click the shopping cart icon') do
  inventory_page.open_cart
end

When('I open the side menu') do
  inventory_page.open_menu
end

When('I click the {string} option of the side menu') do |option|
  click_link option, exact: true
end

When('I open the page {string} directly') do |path|
  visit path
end

# ---- Then: verificaciones de navegacion ----
Then('I should see the products page') do
  expect(inventory_page).to be_displayed
end

Then('I should be back on the login page') do
  expect(login_page).to be_displayed
end

Then('I should be on the cart page') do
  expect(page).to have_current_path('/cart.html')
end

Then('the {string} field contains {string}') do |field, value|
  expect(find_field(field).value).to eq(value)
end
