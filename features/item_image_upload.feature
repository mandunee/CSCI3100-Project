Feature: Upload images for an item
  As a seller
  So that buyers can clearly see what I am selling
  I want to attach images to my item listings

  Background:
    Given a user "Bob" exists
    And I am logged in as "Bob"
    
  Scenario: Successfully uploading an image when creating an item
    Given I am on the Create New Item page
    
    When I fill in "Title" with "Used MacBook Pro"
    And I choose "Good" for "Condition"
    And I fill in "Description" with "Good condition"
    And I fill in "Price" with "8000"
    And I attach the file "spec/fixtures/files/macbook.jpg" to "Images"
    And I press "Create Listing"

    Then I should be on the item page
    And I should see "Used MacBook Pro"
    And I should see an image attached to the item