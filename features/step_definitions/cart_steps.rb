Then('the cart icon shows {int} item(s)') do |count|
  expect(inventory_page.cart_count).to eq(count)
end

Then('the cart icon shows no products') do
  expect(inventory_page).to be_cart_empty
end

Then('the cart contains the following products:') do |table|
  expected = table.raw.flatten
  expect(cart_page).to be_displayed
  expect(cart_page.product_names).to match_array(expected)
  expect(cart_page.prices_count).to eq(expected.size)
  expect(cart_page.shows_remove_buttons?(expected.size)).to be(true)
end

Then('the cart shows the product {string} with the price defined for it') do |product|
  expect(cart_page).to be_displayed
  expect(cart_page.product_price(product)).to eq("$#{TestData::PRODUCTS.fetch(product)}")
end

Then('the quantity of the product {string} in the cart can be edited') do |product|
  expect(cart_page).to be_displayed
  expect(cart_page.quantity_editable?(product)).to be(true)
end
