# Totales esperados calculados con los precios definidos en TestData (no con la UI)
Then('the order summary shows the totals calculated from the selected products') do
  expect(checkout_page).to be_displayed('Checkout: Overview')
  expect(checkout_page.overview_product_names).to match_array(selected_products)

  expected = TestData.expected_summary(selected_products)
  summary  = checkout_page.summary
  expect(summary[:subtotal]).to eq("Item total: $#{expected[:subtotal]}")
  expect(summary[:tax]).to eq("Tax: $#{expected[:tax]}")
  expect(summary[:total]).to eq("Total: $#{expected[:total]}")
end

Then('I should see the confirmation message {string}') do |message|
  expect(checkout_page.complete_message).to eq(message)
end

Then('I should see the checkout error {string}') do |message|
  expect(checkout_page.error_text).to eq(message)
end

Then('I should see a checkout error') do
  expect(checkout_page.error_displayed?).to be(true)
end

# Con un carrito vacio no deberia existir una orden confirmada (BUG-001)
Then('the order is not confirmed') do
  expect(checkout_page.order_confirmed?).to be(false)
end

# ---- Given declarativos: dejan el sistema en un estado inicial (G-W-T) ----
Given('the product {string} is in my cart') do |product|
  find('.inventory_item', text: product).click_button('Add to cart')
  selected_products << product
end

Given('I am on the cart page') do
  inventory_page.open_cart
  expect(page).to have_current_path('/cart.html')
end

Given('I am on the checkout information page') do
  inventory_page.open_cart
  click_button 'Checkout', exact: true
end

Given('I have completed my checkout information') do
  fill_in 'First Name', with: 'Pepito'
  fill_in 'Last Name', with: 'Perez'
  fill_in 'Zip/Postal Code', with: '0591'
  click_button 'Continue', exact: true
end

Given('I have finished my purchase') do
  fill_in 'First Name', with: 'Pepito'
  fill_in 'Last Name', with: 'Perez'
  fill_in 'Zip/Postal Code', with: '0591'
  click_button 'Continue', exact: true
  click_button 'Finish', exact: true
end

Then('I should still be on the checkout information page') do
  expect(checkout_page).to be_displayed('Checkout: Your Information')
end
