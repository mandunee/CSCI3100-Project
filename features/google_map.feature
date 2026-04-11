@javascript
Feature: Google Map Visibility
  As a student buyer
  I want to see the location of items on a map
  So I can plan my pickup route

  Scenario: Viewing the map on the homepage
    Given I am on the home page
    Then I should see an element with id "map"
    And I should see "listings"
