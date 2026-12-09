Then('the order summary shows the totals calculated from the selected products') do
  expect(checkout_page).to be_displayed('Checkout: Overview')
  expect(checkout_page.overview_product_names).to match_array(selected_products)
  expect(checkout_page.overview_details_displayed?).to be(true)

  expected = TestData.expected_summary(selected_products)
  summary  = checkout_page.summary
  expect(summary[:subtotal]).to eq("Item total: $#{expected[:subtotal]}")
  expect(summary[:tax]).to eq("Tax: $#{expected[:tax]}")
  expect(summary[:total]).to eq("Total: $#{expected[:total]}")
end

Then('I should see the confirmation message {string}') do |message|
  expect(checkout_page.confirmation_screen_displayed?).to be(true)
  expect(checkout_page.complete_message).to eq(message)
end

Then('I should see the checkout error {string}') do |message|
  expect(checkout_page.error_text).to eq(message)
  expect(checkout_page.error_shown_with?(message)).to be(true)
end

Then('I should see a checkout error') do
  expect(checkout_page.error_displayed?).to be(true)
  expect(checkout_page.error_text).to start_with('Error:')
end

Then('I should not see the order confirmation') do
  expect(checkout_page.order_confirmed?).to be(false)
  expect(checkout_page.thank_you_shown?).to be(false)
  expect(checkout_page.at_confirmation_path?).to be(false)
end

Then('I should still be on the checkout information page') do
  expect(checkout_page).to be_displayed('Checkout: Your Information')
  expect(checkout_page.information_form_displayed?).to be(true)
end
