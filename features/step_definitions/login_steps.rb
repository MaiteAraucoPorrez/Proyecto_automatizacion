Then('I should see the error {string}') do |message|
  expect(login_page.error_text).to eq(message)
end

Then('the error message contains {string}') do |text|
  expect(login_page.error_text).to include(text)
end

Then('the list of products appears within {int} seconds') do |seconds|
  elapsed = inventory_page.seconds_until_displayed
  expect(elapsed).not_to be_nil, 'La lista de productos nunca aparecio'
  expect(elapsed).to be <= seconds, "La lista de productos aparecio en #{elapsed.round(1)} s (maximo #{seconds} s)"
end

Given('I have a second browser tab open with the same session') do
  @first_tab  = base_page.current_tab
  @second_tab = base_page.open_new_tab_at(InventoryPage::PATH)
end

When('I switch to the {word} tab') do |which|
  base_page.switch_to_tab(which == 'first' ? @first_tab : @second_tab)
end
