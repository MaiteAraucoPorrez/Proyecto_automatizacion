Given('I am on the SauceDemo login page') do
  login_page.load
  expect(login_page).to be_displayed
end

When('I type {string} in the {string} field') do |text, field|
  base_page.type_in_field(field, text)
end

When('I click the {string} button') do |button|
  base_page.click_button_named(button)
end

When('I click the shopping cart icon') do
  base_page.open_cart
end

When('I open the side menu') do
  base_page.open_menu
end

When('I click the {string} option of the side menu') do |option|
  base_page.click_link_named(option)
end

When('I open the saved link to the products page') do
  inventory_page.open_saved_link
end

Then('I should see the list of products') do
  expect(inventory_page.at_products_path?).to be(true)
  expect(inventory_page).to be_displayed
  expect(inventory_page.products).not_to be_empty
end

Then('I should see {int} products with their name and price') do |count|
  expect(inventory_page.product_names.size).to eq(count)
  inventory_page.product_names.each { |name| expect(name).not_to be_empty }
  inventory_page.product_prices.each do |price|
    expect(price).to match(/\A\$\d+\.\d{2}\z/)
  end
end

Then('I should see the shopping cart and the side menu') do
  expect(base_page.cart_link_displayed?).to be(true)
  expect(base_page.menu_button_displayed?).to be(true)
end

Then('I should be back on the login page') do
  expect(login_page.shown_without_session?).to be(true)
end

Then('I should still be on the login page') do
  expect(login_page.shown_without_session?).to be(true)
end

Then('no products are displayed') do
  expect(inventory_page.no_products_displayed?).to be(true)
end

Then('I should be on the cart page') do
  expect(cart_page.at_cart_path?).to be(true)
  expect(cart_page).to be_displayed
  expect(cart_page.continue_options_displayed?).to be(true)
end

Then('the {string} field contains {string}') do |field, value|
  expect(base_page.field_value(field)).to eq(value)
end

Given('my cart is empty') do
  expect(inventory_page).to be_cart_empty
end
