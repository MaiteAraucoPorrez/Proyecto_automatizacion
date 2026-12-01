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

Given('I am logged out') do
  inventory_page.open_menu
  click_link 'Logout', exact: true
end

# ---- Then: lo que ve el usuario ----
Then('I should see {int} products with their name and price') do |count|
  expect(inventory_page.product_names.size).to eq(count)
  inventory_page.product_prices.each do |price|
    expect(price).to match(/\A\$\d+\.\d{2}\z/)
  end
end

Then('I should see the shopping cart and the side menu') do
  expect(page).to have_css(BasePage::CART_LINK)
  expect(page).to have_css(InventoryPage::MENU_BUTTON)
end

Then('I should still be on the login page') do
  expect(login_page).to be_displayed
end

Then('no products are displayed') do
  expect(page).to have_no_css(InventoryPage::ITEM)
end

# Given declarativos de sesion
Given('I am logged in as {string}') do |user|
  login_page.load
  fill_in 'Username', with: user
  fill_in 'Password', with: 'secret_sauce'
  click_button 'Login', exact: true
  expect(inventory_page).to be_displayed
end

Given('I have typed the credentials of {string}') do |user|
  fill_in 'Username', with: user
  fill_in 'Password', with: 'secret_sauce'
end

Given('my cart is empty') do
  expect(inventory_page).not_to be_cart_badge_displayed
end
