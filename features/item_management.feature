Feature: Item Management
  As a student
  I want to create, edit, and delete my listings
  So that I can sell second-hand items easily

  Background:
    Given the following college exists: "Chung Chi College"
    And a user "John" exists
    And I am logged in as "John"

  Scenario: Creating a new item
    When I visit the new item page
    And I fill in "Title" with "Calculus Textbook"
    And I choose "Good" for "Condition"
    And I fill in "Description" with "Slightly used."
    And I fill in "Price" with "150"
    And I press "Create Listing"
    Then I should see "Item was successfully created"
    And I should see "Calculus Textbook"

  Scenario: Creating a new item without selecting a condition
    When I visit the new item page
    And I fill in "Title" with "Desk Lamp"
    And I fill in "Description" with "Slightly used."
    And I fill in "Price" with "150"
    And I press "Create Listing"
    Then I should see "State can't be blank"

  Scenario: New item form enforces character limits
    When I visit the new item page
    Then "Title" should have a max length of "100"
    And "Description" should have a max length of "1000"

  Scenario: Editing an existing item
    Given I have an item titled "Old Desk" with price "200.0"
    When I am on the item page for "Old Desk"
    And I follow "Edit Item"
    And I fill in "Price" with "180.0"
    And I press "Update Listing"
    Then I should see "Item was successfully updated"
    And I should see "180"

  Scenario: Deleting an existing item
    Given I have an item titled "To Be Deleted" with price "10.0"
    When I am on the items page
    Then I should see "To Be Deleted"
    When I press "Destroy"
    Then I should see "Item was successfully destroyed"
    And I should not see "To Be Deleted"