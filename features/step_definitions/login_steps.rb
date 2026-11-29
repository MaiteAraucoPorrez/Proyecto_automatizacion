Then('I should see the error {string}') do |message|
  expect(login_page.error_text).to eq(message)
end

Then('the error message contains {string}') do |text|
  expect(login_page.error_text).to include(text)
end

# --- Medicion de tiempo (BUG-015: performance_glitch_user tarda ~5 s) ---
When('I start measuring the load time') do
  @load_started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
end

Then('the products page is displayed within {int} seconds') do |seconds|
  inventory_page.displayed?
  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - @load_started_at
  expect(elapsed).to be < seconds, format('La pagina tardo %.2f s en mostrarse (maximo %d s)', elapsed, seconds)
end

# --- BUG-007: dos pestanas con la misma sesion ---
Given('I have a second browser tab open with the same session') do
  @first_tab  = current_window
  @second_tab = open_new_window
  within_window(@second_tab) { visit '/inventory.html' }
end

When('I switch to the {word} tab') do |which|
  switch_to_window(which == 'first' ? @first_tab : @second_tab)
end
