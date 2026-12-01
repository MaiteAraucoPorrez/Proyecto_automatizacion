@catalogo @maximize
Feature: SauceDemo Product Catalog
  In order to choose what to buy
  As a logged in customer
  I want to see the products with their prices and sort them

  Background:
    Given I am logged in as "standard_user"

  Scenario: View the product catalog
    When I view the products page
    Then I should see the following products with their prices:
      | Product                           | Price  |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |
    And the product prices match the prices defined for testing

  Scenario Outline: Sort the products
    When I select "<option>" in the sort dropdown
    Then the products are sorted by "<option>"

    Examples:
      | option              |
      | Name (A to Z)       |
      | Name (Z to A)       |
      | Price (low to high) |
      | Price (high to low) |

  # BUG-005: el sexto producto tiene un nombre tecnico en lugar de uno comercial
  @bug @BUG-005
  Scenario: Every product has a commercial name
    When I view the products page
    And I scroll down to the last product
    Then the product catalog shows the product "Sauce Labs T-Shirt (Red)"
