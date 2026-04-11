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

  Scenario: Rejecting a non-image file upload when creating an item
    Given I am on the Create New Item page

    When I fill in "Title" with "Invalid PDF Upload"
    And I fill in "Description" with "Trying to upload a PDF"
    And I fill in "Price" with "100"
    And I attach the file "spec/fixtures/files/document.pdf" to "Images"
    And I press "Create Listing"

    Then I should remain on the Create New Item page
    And I should see "must be a JPEG, PNG, WEBP, or GIF"
    And an item titled "Invalid PDF Upload" should not exist

  Scenario: Rejecting an image larger than 5MB when creating an item
    Given I am on the Create New Item page

    When I fill in "Title" with "Too Large Image Upload"
    And I fill in "Description" with "Trying to upload a huge image"
    And I fill in "Price" with "100"
    And I attach the file "spec/fixtures/files/too_large_image.jpg" to "Images"
    And I press "Create Listing"

    Then I should remain on the Create New Item page
    And I should see "too large (maximum is 5MB)"
    And an item titled "Too Large Image Upload" should not exist