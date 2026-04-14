@javascript
Feature: Item Details Page
  As a student buyer
  I want to see the exact pickup location of an item on a map
  So that I can find it easily

  Scenario: Viewing an item's specific pickup location
    Given an item "CUHK Hoodie" exists with college coordinates for "Morningside College"
    When I am on the details page for "CUHK Hoodie"
    Then I should see the map
    And I should see either "Detecting your location" or "Map unavailable"
