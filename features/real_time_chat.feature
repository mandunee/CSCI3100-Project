Feature: Real Time Chat
  As a buyer or seller
  I want to send messages instantly in a chat room
  So that I can negotiate a deal quickly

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
