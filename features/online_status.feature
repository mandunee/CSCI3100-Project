@javascript
Feature: Online Status Indicators
  As a buyer or seller
  I want to see if the other person is currently online
  So that I know whether to expect an immediate response

  Background:
    Given the following college exists: "Shaw College"
    And a buyer "Buyer" "Bob" and a seller "Seller" "Sam" exist
    And an item "Desk" exists sold by "Sam"
    And a chat room exists between "Bob" and "Sam" for "Desk"

  Scenario: Viewing real-time online status
    Given I am logged in as "Bob"
    And I am on the chat room page
    Then I should see "Sam is Offline"
    
    When "Sam" comes online
    Then I should see "Sam is Online"
    
    When "Sam" goes offline
    Then I should see "Sam is Offline"

  Scenario: Real-time status update without page refresh
    Given I am logged in as "Bob"
    And I am on the chat room page
    And I execute javascript to set a test variable
    Then I should see "Sam is Offline"
    
    When "Sam" comes online
    Then I should see "Sam is Online"
    And the test variable should still be set
    
    When "Sam" goes offline
    Then I should see "Sam is Offline"
    And the test variable should still be set
