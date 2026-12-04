Then('the cart badge shows {int} item(s)') do |count|
  expect(inventory_page.cart_count).to eq(count)
end

Then('the cart badge is not displayed') do
  expect(inventory_page).not_to be_cart_badge_displayed
end

Then('the cart contains the following products:') do |table|
  expected = table.raw.flatten
  expect(cart_page).to be_displayed
  expect(cart_page.product_names).to match_array(expected)
  expect(page).to have_css('.cart_item .inventory_item_price', count: expected.size)
  expect(page).to have_button('Remove', count: expected.size)
end

# El precio esperado viene de TestData, no de la UI
Then('the cart shows the product {string} with the price defined for it') do |product|
  expect(cart_page).to be_displayed
  expect(cart_page.product_price(product)).to eq("$#{TestData::PRODUCTS.fetch(product)}")
end

Then('the quantity of the product {string} in the cart can be edited') do |product|
  expect(cart_page).to be_displayed
  expect(cart_page.quantity_editable?(product)).to be(true)
end
