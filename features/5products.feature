@catalogo @maximize @criticidad-media
Feature: SauceDemo Product Catalog
  In order to choose what to buy
  As a logged in customer
  I want to see the products with their prices and sort them

  Background:
    Given I am on the SauceDemo login page
    And I type "standard_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the list of products

  Scenario: View the product catalog
    When I scroll down to the last product
    Then I should see the following products with their prices:
      | Product                           | Price  |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |
    And the product prices match the prices defined for testing
    And every product shows its own picture

  # Cada caso parte del orden contrario para que el cambio se note aunque el catalogo ya venga ordenado de A a Z.
  Scenario Outline: Sort the products
    Given I select "<previous>" in the sort dropdown
    When I select "<option>" in the sort dropdown
    Then the sort dropdown shows "<option>"
    And the products are sorted by "<option>"
    And every product shows its own picture

    Examples:
      | previous            | option              |
      | Name (Z to A)       | Name (A to Z)       |
      | Name (A to Z)       | Name (Z to A)       |
      | Price (high to low) | Price (low to high) |
      | Price (low to high) | Price (high to low) |

  Scenario: A product opens its own detail page
    When I click on the name of the product "Sauce Labs Bolt T-Shirt"
    Then the product details show "Sauce Labs Bolt T-Shirt" with the price "$15.99"

  # BUG-005: el sexto producto tiene un nombre tecnico en lugar de uno comercial
  @bug @BUG-005
  Scenario: Every product has a commercial name
    When I scroll down to the last product
    Then the product catalog shows the product "Sauce Labs T-Shirt (Red)"

  # BUG-023: en Dynamic Catalog > Lazy Load al hacer scroll se siguen repitiendo los productos sin fin.
  @bug @BUG-023
  Scenario: Lazy Load shows each product only once
    Given I open the side menu
    And I expand the "Dynamic Catalog" section of the side menu
    And I click "Lazy Load" in the side menu
    When I scroll down 3 times
    Then no product is shown more than once
