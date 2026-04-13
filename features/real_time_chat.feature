Feature: Real Time Chat
  As a buyer or seller
  I want to send messages instantly in a chat room
  So that I can negotiate a deal quickly

  Scenario: Seller cannot start a chat with their own item
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And I am logged in as "Sam"
    When I submit a chat room create request for "Textbook"
    Then I should see "You cannot message yourself."

  Scenario: Sending a message updates the chat room immediately
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    And I am on the chat room page
    When I fill in "message_content" with "Is this still available?"
    And I press "Send"
    Then I should see "Is this still available?" in the chat window
    And I should see "Is this still available?" exactly 1 time in the chat window

  Scenario: Sending an empty message is rejected
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    When I submit a message create request with content "" for the current chat room
    Then the response status should be 422
    And the current chat room should have 0 messages

  Scenario: Graceful handling when an item is deleted during an active chat
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    And I am on the chat room page
    When the item "Textbook" is suddenly deleted
    And I fill in "message_content" with "I will buy it!"
    And I press "Send"
    Then I should be redirected to the inbox
    And I should see "This chat room no longer exists."

  @javascript
  Scenario: Pressing Enter sends a chat message
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    And I am on the chat room page
    When I type "Enter should send" and press Enter in the chat input
    Then I should see "Enter should send" in the chat window
    And the latest chat message should be sent by "Bob"

  @javascript
  Scenario: Shift + Enter creates a newline without sending immediately
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    And I am on the chat room page
    When I type "Line one" then press Shift+Enter then type "Line two" in the chat input
    Then the chat input should contain "Line one\nLine two"
    When I press "Send"
    Then I should see "Line one" in the chat window
    And I should see "Line two" in the chat window

  @javascript
  Scenario: Chat input grows when typing multiple lines
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Bob"
    And I am on the chat room page
    When I record the chat input height
    And I type multiline content in the chat input
    Then the chat input height should increase

  Scenario: Starting chat twice does not create duplicate chat rooms
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And I am logged in as "Bob"
    When "Bob" starts a new chat room for "Textbook"
    And "Bob" starts a new chat room for "Textbook"
    Then "Bob" should have exactly 1 chat room for "Textbook"

  @javascript
  Scenario: Reserving in one chat updates status in other open chats
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And a user "Alice" exists
    And "Alice" starts a new chat room for "Textbook"
    And "Alice" opens the chat room for "Textbook" as buyer
    And "Sam" opens the chat room for "Textbook" with buyer "Bob"
    When "Sam" confirms and presses "Reserve for this buyer"
    Then "Alice" should see "Reserved" in the current page

  Scenario: Long item titles stay safe in the header
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item with 100 character title exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for the long title item
    And I am logged in as "Sam"
    And I am on the chat room page
    Then the chat item title should be truncated

  Scenario: Status badge trigger stays on one line
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Textbook" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Textbook"
    And I am logged in as "Sam"
    And I am on the chat room page
    Then the status actions trigger should be non-wrapping
