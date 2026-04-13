@javascript
Feature: Google Map On Item Detail
  As a student buyer
  I want to see the exact pickup location of an item on a map
  So that I can assess logistics before messaging the seller

  Scenario: Viewing an item's specific pickup location
    Given an item "CUHK Hoodie" exists with coordinates 22.4192, 114.2068
    When I am on the details page for "CUHK Hoodie"
    Then I should see an element with id "single-item-map"
    And I should see either "Detecting your location" or "Map unavailable"
