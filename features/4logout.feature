@logout @maximize @criticidad-alta
Feature: SauceDemo Logout
  In order to protect my account
  As a logged in customer
  I want to log out of the application

  Background:
    Given I am on the SauceDemo login page
    And I type "standard_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the list of products

  Scenario: Logout from the products page
    When I open the side menu
    And I click the "Logout" option of the side menu
    Then I should be back on the login page
    And the "Username" field contains ""
    And the "Password" field contains ""

  Scenario: Products page cannot be accessed after logging out
    Given I open the side menu
    And I click the "Logout" option of the side menu
    When I open the saved link to the products page
    Then the error message contains "when you are logged in"
    And I should still be on the login page
    And no products are displayed

  # BUG-007: cerrar sesion en una pestana no afecta a la otra pestana abierta
  @bug @BUG-007
  Scenario: Logging out in one tab ends the session in the other open tab
    Given I have a second browser tab open with the same session
    When I switch to the second tab
    And I open the side menu
    And I click the "Logout" option of the side menu
    And I switch to the first tab
    Then I should be back on the login page
    And no products are displayed
