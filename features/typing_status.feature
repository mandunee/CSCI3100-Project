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

  Scenario: Navigating away while typing clears typing indicator and keeps inbox notifications working
    Given both "Bob" and "Sam" are in the same chat room page

    When typing from "Sam" is broadcast in the chat room
    Then "Bob" should see "Sam is typing..."

    When "Sam" navigates to the inbox page
    Then "Bob" should not see "Sam is typing..."

    When "Bob" sends "Hello Sam" in the chat room
    Then "Sam" should have 1 unread in this chat room
    And "Sam" should see "1 unread" in the current page

  Scenario: Typing then leaving unsent keeps inbox notifications live
    Given both "Bob" and "Sam" are in the same chat room page
    When "Sam" types but does not send in the chat room
    And "Sam" pauses for 3 seconds
    And "Sam" navigates to the inbox page
    And "Bob" sends "Are you there?" in the chat room
    Then "Sam" should have 1 unread in this chat room
    And "Sam" should see "1 unread" in the current page

  Scenario: Immediate navigation after typing still keeps inbox notifications live
    Given both "Bob" and "Sam" are in the same chat room page
    When "Sam" types and immediately navigates to the inbox page
    And "Bob" sends "Ping" in the chat room
    Then "Sam" should have 1 unread in this chat room
    And "Sam" should see "1 unread" in the current page
