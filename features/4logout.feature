@logout @maximize
Feature: SauceDemo Logout
  In order to protect my account
  As a logged in customer
  I want to log out of the application

  Background:
    Given I am logged in as a standard user

  Scenario: Logout from the products page
    When I log out
    Then I should be back on the login page

  Scenario: Products page cannot be accessed after logging out
    When I log out
    And I open the page "/inventory.html" directly
    Then the error message contains "when you are logged in"

  # BUG-007: cerrar sesion en una pestana no afecta a la otra pestana abierta
  @bug @BUG-007
  Scenario: Logging out in one tab ends the session in the other open tab
    Given I have a second browser tab open with the same session
    When I log out from the second tab
    And I go back to the first tab
    Then I should be back on the login page
