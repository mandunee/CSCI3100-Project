@javascript
Feature: Typing Status Indicator
  As a buyer or seller
  I want to see when the other person is typing
  So that I know a response is coming

  Background:
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Desk" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Desk"

  Scenario: Showing typing indicator while the other user is typing
    Given I am logged in as "Bob"
    And I am on the chat room page

    When "Sam" starts typing in the chat room
    Then I should see "Sam is typing..."

  Scenario: Clearing typing indicator when typing stops
    Given I am logged in as "Bob"
    And I am on the chat room page

    When "Sam" starts typing in the chat room
    Then I should see "Sam is typing..."

    When "Sam" stops typing in the chat room
    Then I should not see "Sam is typing..."
