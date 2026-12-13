@login @maximize @criticidad-alta
Feature: SauceDemo Login
  In order to buy products on SauceDemo
  As a customer
  I want to log in with my credentials

  Scenario: Login successfully with a standard user
    Given I am on the SauceDemo login page
    When I type "standard_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    Then I should see the list of products
    And I should see 6 products with their name and price
    And every product shows its own picture
    And I should see the shopping cart and the side menu

  Scenario: Login with a locked out user
    Given I am on the SauceDemo login page
    When I type "locked_out_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    Then I should see the error "Epic sadface: Sorry, this user has been locked out."
    And I should still be on the login page
    And no products are displayed

  Scenario Outline: Login with invalid credentials
    Given I am on the SauceDemo login page
    When I type "<user>" in the "Username" field
    And I type "<password>" in the "Password" field
    And I click the "Login" button
    Then I should see the error "<error>"
    And I should still be on the login page

    Examples:
      | user          | password     | error                                                                     |
      | standard_user | wrong_pass   | Epic sadface: Username and password do not match any user in this service |
      | invalid_user  | secret_sauce | Epic sadface: Username and password do not match any user in this service |
      |               | secret_sauce | Epic sadface: Username is required                                        |
      | standard_user |              | Epic sadface: Password is required                                        |

  Scenario: Products page cannot be accessed without logging in
    Given I am on the SauceDemo login page
    When I open the saved link to the products page
    Then the error message contains "when you are logged in"
    And I should still be on the login page
    And no products are displayed
