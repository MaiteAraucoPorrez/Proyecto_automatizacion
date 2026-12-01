@usuarios-especiales @bug @maximize
Feature: SauceDemo special users (known bugs)
  In order to know the quality of the application with every test profile
  As a tester
  I want to check the main flows with problem_user, error_user, visual_user and performance_glitch_user

  # Estos escenarios documentan los bugs encontrados durante las pruebas.
  # Fallan a proposito mientras el bug siga presente (perfil: bundle exec cucumber -p bug).
  # Un bug en particular se ejecuta con su etiqueta, por ejemplo: bundle exec cucumber -p bug -t @BUG-013

  Scenario Outline: Product images are the ones of each product
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I view the products page
    Then no product shows the error image

    @BUG-008
    Examples:
      | user         |
      | problem_user |

    @BUG-021
    Examples:
      | user        |
      | visual_user |

  Scenario Outline: Product prices are the ones defined for testing
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I view the products page
    Then the product prices match the prices defined for testing

    @BUG-021
    Examples:
      | user        |
      | visual_user |

  Scenario Outline: Sort the products with a special user
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I select "<option>" in the sort dropdown
    Then the products are sorted by "<option>"

    @BUG-009
    Examples:
      | user         | option              |
      | problem_user | Name (Z to A)       |
      | problem_user | Price (high to low) |

  Scenario Outline: Sorting does not raise an error alert
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I select "<option>" in the sort dropdown accepting any browser alert
    Then no error alert was shown
    And the products are sorted by "<option>"

    @BUG-017
    Examples:
      | user       | option              |
      | error_user | Price (low to high) |

  Scenario Outline: Add a product to the cart from the products page
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I click "Add to cart" on the product "<product>"
    Then the cart badge shows 1 item
    And the product "<product>" shows the "Remove" button

    @BUG-010
    Examples:
      | user         | product                           |
      | problem_user | Sauce Labs Bolt T-Shirt           |
      | problem_user | Sauce Labs Fleece Jacket          |
      | problem_user | Test.allTheThings() T-Shirt (Red) |

    @BUG-016
    Examples:
      | user       | product                           |
      | error_user | Sauce Labs Bolt T-Shirt           |
      | error_user | Sauce Labs Fleece Jacket          |
      | error_user | Test.allTheThings() T-Shirt (Red) |

  Scenario Outline: Remove a product from the products page
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    And I click "Add to cart" on the product "Sauce Labs Backpack"
    When I click "Remove" on the product "Sauce Labs Backpack"
    Then the cart badge is not displayed
    And the product "Sauce Labs Backpack" shows the "Add to cart" button

    @BUG-011
    Examples:
      | user         |
      | problem_user |

    @BUG-016
    Examples:
      | user       |
      | error_user |

  Scenario Outline: A product opens its own detail page
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I click on the name of the product "<product>"
    Then the product details show "<product>" with the price "<price>"

    @BUG-012
    Examples:
      | user         | product             | price  |
      | problem_user | Sauce Labs Backpack | $29.99 |

  Scenario Outline: The checkout form keeps the information typed by the customer
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    And I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "Juan" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0000" in the "Zip/Postal Code" field
    Then the "First Name" field contains "Juan"
    And the "Last Name" field contains "Perez"
    And the "Zip/Postal Code" field contains "0000"

    @BUG-013
    Examples:
      | user         |
      | problem_user |

    @BUG-018
    Examples:
      | user       |
      | error_user |

  Scenario Outline: Complete a purchase from start to finish with a special user
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    And I click "Add to cart" on the product "Sauce Labs Backpack"
    And I click the shopping cart icon
    And I click the "Checkout" button
    When I type "Juan" in the "First Name" field
    And I type "Perez" in the "Last Name" field
    And I type "0000" in the "Zip/Postal Code" field
    And I click the "Continue" button
    And I click the "Finish" button
    Then I should see the confirmation message "Thank you for your order!"

    @BUG-013
    Examples:
      | user         |
      | problem_user |

    @BUG-019
    Examples:
      | user       |
      | error_user |

  Scenario Outline: The About link of the side menu leads to the Sauce Labs site
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    And I click the "Login" button
    And I should see the products page
    When I open the side menu
    And I click the "About" option of the side menu
    Then I should be on the Sauce Labs home page

    @BUG-014
    Examples:
      | user         |
      | problem_user |

  Scenario Outline: The products page loads in an acceptable time
    Given I am on the SauceDemo login page
    And I type "<user>" in the "Username" field
    And I type "secret_sauce" in the "Password" field
    When I start measuring the load time
    And I click the "Login" button
    Then the products page is displayed within 2 seconds

    @BUG-015
    Examples:
      | user                    |
      | performance_glitch_user |
