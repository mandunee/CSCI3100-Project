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
    Then I should see "Inbox"
    And I should see "Desk"
    And I should see "Sam (Seller)"

  Scenario: Viewing the inbox as a seller
    Given I am logged in as "Sam"
    When I visit the inbox page
    Then I should see "Inbox"
    And I should see "Desk"
    And I should see "Bob (Buyer)"

  Scenario: Viewing an empty inbox
    Given a user "Alice" exists
    And I am logged in as "Alice"
    When I visit the inbox page
    Then I should see "No conversations yet."

  Scenario: Unauthenticated user is redirected when visiting inbox
    When I visit the inbox page
    Then I should see "Welcome back"

  Scenario: Unauthenticated user is redirected when visiting a chat room URL directly
    When I directly visit the current chat room URL
    Then I should see "Welcome back"

  Scenario: Non-participant cannot access another user's chat room
    Given a user "Alice" exists
    And I am logged in as "Alice"
    When I directly visit the current chat room URL
    Then I should see "You are not authorized to view this chat."

  Scenario: Inbox unread snapshot endpoint returns JSON for signed-in user
    Given I am logged in as "Bob"
    When I request unread snapshot JSON
    Then the response status should be 200
    And the response JSON should contain key "unread_total"

  Scenario: Mark-read endpoint returns forbidden for non-participant
    Given a user "Alice" exists
    And I am logged in as "Alice"
    When I mark the current chat room as read via endpoint
    Then the response status should be 403

  Scenario: Mark-read endpoint clears unread count for participant
    Given I am logged in as "Sam"
    And "Bob" sends "unread-ping" in the chat room
    When I mark the current chat room as read via endpoint
    Then the response status should be 200
    And "Sam" should have 0 unread in this chat room

  @javascript
  Scenario: Leaving active chat should allow unread notifications
    Given "Bob" is active in the chat room
    And "Sam" is active in the chat room
    When "Sam" leaves the chat room to the inbox
    And "Bob" sends "new-offer" in the chat room
    Then the latest chat message should be sent by "Bob"
    Then "Sam" should have 1 unread in this chat room
    Then "Sam" should see "1 unread" in the current page

  Scenario: Chat room page keeps the inbox panel visible
    Given I am logged in as "Bob"
    And I am on the chat room page
    Then I should see "Inbox"
    And I should see "Desk"

  @javascript
  Scenario: Starting a new chat room updates the inbox without refresh
    Given the following college exists: "Shaw College"
    And a buyer "Buyer2" "Bob2" and a seller "Seller2" "Sam2" exist
    And an item "Lamp2" exists sold by "Sam2"
    And "Sam2" is on the inbox page
    When "Bob2" starts a new chat room for "Lamp2"
    Then "Sam2" should see "Lamp2" in the current page