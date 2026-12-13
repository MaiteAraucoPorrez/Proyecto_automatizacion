@carrito @maximize @criticidad-alta
Feature: SauceDemo Shopping Cart
  In order to buy products
  As a logged in customer
  I want to manage the products in my cart

  Background:
    Given I am on the SauceDemo login page
    And I type "standard_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the list of products

  Scenario: Add one product to the cart
    When I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    Then the cart icon shows 1 item
    And the cart contains the following products:
      | Sauce Labs Backpack |

  Scenario: Add several products to the cart
    When I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click "Add to cart" on the product "Sauce Labs Bike Light"
    And I click the shopping cart icon
    Then the cart icon shows 2 items
    And the cart contains the following products:
      | Sauce Labs Backpack   |
      | Sauce Labs Bike Light |

  Scenario Outline: Each product is shown in the cart with its price
    When I click "Add to cart" on the product "<product>"
    And I click the shopping cart icon
    Then the cart shows the product "<product>" with the price defined for it

    Examples:
      | product                           |
      | Sauce Labs Backpack               |
      | Sauce Labs Bike Light             |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Sauce Labs Onesie                 |
      | Test.allTheThings() T-Shirt (Red) |

  Scenario: Remove a product from the cart
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click "Add to cart" on the product "Sauce Labs Bike Light"
    And I click the shopping cart icon
    When I click "Remove" on the product "Sauce Labs Backpack"
    Then the cart contains the following products:
      | Sauce Labs Bike Light |
    And the cart icon shows 1 item

  Scenario: Remove the only product from the products page
    Given I click "Add to cart" on the product "Sauce Labs Onesie"
    When I click "Remove" on the product "Sauce Labs Onesie"
    Then the cart icon shows no products
    And the product "Sauce Labs Onesie" shows the "Add to cart" button

  # BUG-002: Reset App State vacia el contador pero los botones siguen en "Remove"
  @bug @BUG-002
  Scenario: Reset App State leaves the products page as a clean store
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    When I open the side menu
    And I click the "Reset App State" option of the side menu
    Then the cart icon shows no products
    And the product "Sauce Labs Backpack" shows the "Add to cart" button

  # BUG-006: la cantidad (QTY) del carrito es texto fijo en 1
  @bug @BUG-006
  Scenario: Quantity of a product can be modified in the cart
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    When I click the shopping cart icon
    Then the quantity of the product "Sauce Labs Backpack" in the cart can be edited
