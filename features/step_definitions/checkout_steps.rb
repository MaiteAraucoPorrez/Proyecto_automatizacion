Then('the order summary shows the totals calculated from the selected products') do
  expect(checkout_page).to be_displayed('Checkout: Overview')
  expect(checkout_page.overview_product_names).to match_array(selected_products)

  expect(page).to have_text('Payment Information')
  expect(page).to have_text('Shipping Information')
  expect(page).to have_button('Finish')
  expect(page).to have_button('Cancel')

  expected = TestData.expected_summary(selected_products)
  summary  = checkout_page.summary
  expect(summary[:subtotal]).to eq("Item total: $#{expected[:subtotal]}")
  expect(summary[:tax]).to eq("Tax: $#{expected[:tax]}")
  expect(summary[:total]).to eq("Total: $#{expected[:total]}")
end

Then('I should see the confirmation message {string}') do |message|
  expect(checkout_page).to be_displayed('Checkout: Complete!')
  expect(checkout_page.complete_message).to eq(message)
  expect(page).to have_css('.complete-text')
  expect(page).to have_button('Back Home')
end

Then('I should see the checkout error {string}') do |message|
  expect(checkout_page.error_text).to eq(message)
  expect(page).to have_css(CheckoutPage::ERROR_MESSAGE, text: message)
end

Then('I should see a checkout error') do
  expect(checkout_page.error_displayed?).to be(true)
  expect(checkout_page.error_text).to start_with('Error:')
end

# BUG-001: con un carrito vacio no deberia existir una orden confirmada
Then('the order is not confirmed') do
  expect(checkout_page.order_confirmed?).to be(false)
  expect(page).to have_no_text('Thank you for your order!')
  expect(page).to have_no_current_path('/checkout-complete.html')
end

Then('I should still be on the checkout information page') do
  expect(checkout_page).to be_displayed('Checkout: Your Information')
  expect(page).to have_current_path('/checkout-step-one.html')
  expect(page).to have_field('First Name')
  expect(page).to have_field('Last Name')
  expect(page).to have_field('Zip/Postal Code')
end
