@checkout @maximize
Feature: SauceDemo Checkout
  In order to receive my products
  As a logged in customer
  I want to complete the purchase with the correct totals

  Background:
    Given I am on the SauceDemo login page
    And I type "standard_user" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page

  Scenario: Complete a purchase successfully
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "Pepito" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0591" in the "Zip/Postal Code" field
    And I click the "Continue" button
    And I click the "Finish" button
    Then I should see the confirmation message "Thank you for your order!"
    And the cart badge is not displayed

  Scenario Outline: The order summary validates item total, tax and total of two products
    Given I click "Add to cart" on the product "<product1>"
    And I click "Add to cart" on the product "<product2>"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "Pepito" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0591" in the "Zip/Postal Code" field
    And I click the "Continue" button
    Then the order summary shows the totals calculated from the selected products

    Examples:
      | product1                 | product2                          |
      | Sauce Labs Backpack      | Sauce Labs Bike Light             |
      | Sauce Labs Onesie        | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Bolt T-Shirt  | Test.allTheThings() T-Shirt (Red) |

  Scenario Outline: Checkout requires first name, last name and postal code
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "<first>" in the "First Name" field
    And I type "<last>" in the "Last Name" field
    And I type "<zip>" in the "Zip/Postal Code" field
    And I click the "Continue" button
    Then I should see the checkout error "<error>"
    And I should still be on the checkout information page

    Examples:
      | first  | last  | zip  | error                          |
      | Pepito | Perez |      | Error: Postal Code is required |
      | Pepito |       | 0591 | Error: Last Name is required   |
      |        | Perez | 0591 | Error: First Name is required  |
      |        |       |      | Error: First Name is required  |

  Scenario: Cancel the checkout and keep the products in the cart
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I click the "Cancel" button
    Then I should be on the cart page
    And the cart contains the following products:
      | Sauce Labs Backpack |

  Scenario: Cancel the order from the overview and keep the cart
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    And I type "Pepito" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0591" in the "Zip/Postal Code" field
    And I click the "Continue" button
    When I click the "Cancel" button
    Then I should see the products page
    And the cart badge shows 1 item

  Scenario: Go back to the products page after finishing the purchase
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    And I type "Pepito" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0591" in the "Zip/Postal Code" field
    And I click the "Continue" button
    And I click the "Finish" button
    When I click the "Back Home" button
    Then I should see the products page
    And the cart badge is not displayed

  # BUG-001: SauceDemo deja iniciar el checkout con el carrito vacio.
  # Los escenarios @bug se excluyen de las corridas normales; se ejecutan con: bundle exec cucumber -p bug
  @bug @BUG-001
  # Con el bug, SauceDemo deja recorrer todo el flujo con el carrito vacio y confirma una orden de $0.00.
  # El escenario recorre el flujo completo para que el video muestre el defecto de principio a fin.
  Scenario: An order cannot be completed with an empty cart
    Given my cart is empty
    When I click the shopping cart icon
    And I click the "Checkout" button
    And I type "Juan" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "1234" in the "Zip/Postal Code" field
    And I click the "Continue" button
    And I click the "Finish" button
    Then the order is not confirmed

  # BUG-022: el total de articulos muestra decimales de mas ($57.980000000000004) por un error de punto flotante.
  # Con TestData el esperado es $57.98; lo mismo pasa con Fleece Jacket + Bike Light ($59.98).
  @bug @BUG-022
  Scenario: Item total is displayed with two decimals
    Given I click "Add to cart" on the product "Sauce Labs Fleece Jacket"
    And I click "Add to cart" on the product "Sauce Labs Onesie"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "Pepito" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0591" in the "Zip/Postal Code" field
    And I click the "Continue" button
    Then the order summary shows the totals calculated from the selected products

  # BUG-003: el formulario acepta solo espacios en blanco
  # (se escribe como Scenario y no como Outline porque Gherkin recorta los espacios de las celdas de una tabla)
  @bug @BUG-003
  Scenario: Checkout rejects fields that contain only blank spaces
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "   " in the "First Name" field
    And I type "   " in the "Last Name" field
    And I type "   " in the "Zip/Postal Code" field
    And I click the "Continue" button
    Then I should see a checkout error
    And I should still be on the checkout information page

  # BUG-004: el formulario no valida el formato de los datos del comprador
  @bug @BUG-004
  Scenario Outline: Checkout validates the format of the buyer information
    Given I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "<first>" in the "First Name" field
    And I type "<last>" in the "Last Name" field
    And I type "<zip>" in the "Zip/Postal Code" field
    And I click the "Continue" button
    Then I should see a checkout error
    And I should still be on the checkout information page

    Examples:
      | first    | last     | zip      |
      | 12345!@# | 12345!@# | ABCDE!!! |
