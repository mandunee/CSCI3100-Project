Feature: Item Search using pg_search
  As a student
  I want to search for items by keywords
  So that I can quickly find what I want to buy

  Background:
    Given the following college exists: "Shaw College"
    And a user "Alice" exists
    And I am logged in as "Alice"
    And the following items exist:
      | title              | description      | price  | state    |
      | Calculus Textbook  | Mathematics base | 150.0  | Good     |
      | Physics Textbook   | Advanced physics | 200.0  | Good     |
      | Samsung Galaxy S21 | Android phone    | 500.0  | Fair     |
      | Apple Pencil       | iPad accessory   | 80.0   | Like New |
      | laptop             | New laptop       | 100.0  | Good     |
      | Apple MacBook Pro  | Laptop           | 8000.0 | Like New |
      | Apple iPad Air     | Tablet           | 4000.0 | Good     |

  Scenario: Searching by exact title match
    When I am on the home page
    And I fill in "query" with "Calculus"
    And I press "Search"
    Then I should see "Calculus Textbook"
    And I should not see "Physics Textbook"

  Scenario: Searching ignores leading and trailing whitespace
    When I am on the home page
    And I fill in "query" with "   Calculus   "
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
    And I fill in "query" with "Samsnug"
    And I press "Search"
    Then I should see "Samsung Galaxy"

  Scenario: Showing a typo suggestion when a minor typo is made
    When I am on the home page
    And I fill in "query" with "latop"
    And I press "Search"
    Then I should see "Showing results for: laptop."
    And I should see "laptop" 

  @javascript
  Scenario: Seeing suggestions when typing 2 or more characters
    When I am on the items page
    And I type "Apple" into the search box
    Then I should see a search dropdown containing "Apple MacBook Pro"
    And I should see "Apple iPad Air" in the search dropdown
    And I should see "Apple Pencil" in the search dropdown
    And I should not see "Samsung Galaxy" in the search dropdown

  @javascript
  Scenario: Dropdown is hidden when typing less than 2 characters
    When I am on the items page
    And I type "A" into the search box
    Then the search dropdown should be hidden

  @javascript
  Scenario: Seeing no results message in dropdown
    When I am on the items page
    And I type "Sony PlayStation" into the search box
    Then I should see "No results found" in the search dropdown

  Scenario: Sold items do not appear in marketplace listing
    Given the following items exist:
      | title          | description    | price  | state | status |
      | Used Textbook  | Old book       | 50.0   | Good  | Sold   |
    When I am on the home page
    Then I should see "Calculus Textbook"
    And I should see "Physics Textbook"
    And I should not see "Used Textbook"

  Scenario: Sold items do not appear in search results
    Given the following items exist:
      | title          | description    | price  | state | status |
      | Used Textbook  | Old book       | 50.0   | Good  | Sold   |
    When I am on the home page
    And I fill in "query" with "Textbook"
    And I press "Search"
    Then I should see "Calculus Textbook"
    Then I should see "Physics Textbook"
    And I should not see "Used Textbook"

  @javascript
  Scenario: Sold items do not appear in search dropdown suggestions
    Given the following items exist:
      | title          | description    | price  | state | status |
      | Used Textbook  | Old book       | 50.0   | Good  | Sold   |
    When I am on the items page
    And I type "Textbook" into the search box
    Then I should see a search dropdown containing "Calculus Textbook"
    And I should see "Physics Textbook" in the search dropdown
    And I should not see "Used Textbook" in the search dropdown