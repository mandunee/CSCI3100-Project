Feature: Inbox / Chat Rooms Index
  As a user
  I want to view my inbox and see all active chat rooms
  So that I can keep track of my negotiations

  Background:
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Desk" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Desk"

  Scenario: Viewing the inbox as a buyer
    Given I am logged in as "Bob"
    When I visit the inbox page
    Then I should see "Your Messages"
    And I should see "Desk"
    And I should see "Sam (Seller)"

  Scenario: Viewing the inbox as a seller
    Given I am logged in as "Sam"
    When I visit the inbox page
    Then I should see "Your Messages"
    And I should see "Desk"
    And I should see "Bob (Buyer)"

  Scenario: Viewing an empty inbox
    Given a user "Alice" exists
    And I am logged in as "Alice"
    When I visit the inbox page
    Then I should see "You don't have any messages yet."

  @javascript
  Scenario: Leaving active chat should allow unread notifications
    Given "Bob" is active in the chat room
    And "Sam" is active in the chat room
    When "Sam" leaves the chat room to the inbox
    And "Bob" sends "new-offer" in the chat room
    Then the latest chat message should be sent by "Bob"
    Then "Sam" should have 1 unread in this chat room
    Then "Sam" should see "1 unread" in the current page

  Scenario: Chat room page shows inbox sidebar shortcuts
    Given I am logged in as "Bob"
    And I am on the chat room page
    Then I should see "Conversations"
    And I should see a navigation link to "Inbox"
    When I follow "Inbox"
    Then I should see "Your Messages"