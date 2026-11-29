When('I log in with user {string} and password {string}') do |user, password|
  login_page.login_as(user, password)
end

Then('I should see the products page') do
  expect(inventory_page).to be_displayed
end

Then('I should see the error {string}') do |message|
  expect(login_page.error_text).to eq(message)
end

Then('the error message contains {string}') do |text|
  expect(login_page.error_text).to include(text)
end

When('I log out') do
  inventory_page.logout
end

Then('I should be back on the login page') do
  expect(login_page).to be_displayed
end

# Medicion de tiempo (BUG-015: performance_glitch_user tarda ~5 s)
When('I log in as the user {string} and start measuring the time') do |user|
  login_page.load
  @login_started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  login_page.login_as(user, ENV['PSW'])
end

Then('the products page is displayed within {int} seconds') do |seconds|
  inventory_page.displayed?
  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - @login_started_at
  expect(elapsed).to be < seconds, format('La pagina tardo %.2f s en mostrarse (maximo %d s)', elapsed, seconds)
end

# BUG-007: dos pestanas con la misma sesion
Given('I have a second browser tab open with the same session') do
  @first_tab = current_window
  @second_tab = open_new_window
  within_window(@second_tab) { visit '/inventory.html' }
end

When('I log out from the second tab') do
  switch_to_window(@second_tab)
  inventory_page.logout
end

When('I go back to the first tab') do
  switch_to_window(@first_tab)
end
