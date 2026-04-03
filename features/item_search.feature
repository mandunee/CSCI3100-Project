Feature: Item Search using pg_search
  As a student
  I want to search for items by keywords
  So that I can quickly find what I want to buy

  Background:
    Given the following college exists: "Shaw College"
    And a user "Alice" exists
    And I am logged in as "Alice"
    And the following items exist:
      | title             | description        | price |
      | Calculus Textbook | Mathematics base   | 150.0 |
      | Physics Textbook  | Advanced physics   | 200.0 |
      | Samsung Galaxy S21| Android phone      | 500.0 |
      | Apple Pencil      | iPad accessory     | 80.0  |

  Scenario: Searching by exact title match
    When I am on the home page
    And I fill in "query" with "Calculus"
    And I press "Search"
    Then I should see "Calculus Textbook"
    And I should not see "Physics Textbook"

  Scenario: Searching by description
    When I am on the home page
    And I fill in "query" with "physics"
    And I press "Search"
    Then I should see "Physics Textbook"
    And I should not see "Calculus Textbook"

  Scenario: Searching with a minor typo
    When I am on the home page
    And I fill in "query" with "Samusng"
    And I press "Search"
    Then I should see "Samsung Galaxy S21"
