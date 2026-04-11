@javascript
Feature: Google Map Visibility
  As a student buyer
  I want to see the location of items on a map
  So I can plan my pickup route

  Scenario: Viewing the map on the homepage
    Given I am on the home page
    Then I should see an element with id "map"
    And I should see "listings"
@javascript
Scenario: Student searches for a campus landmark on the map
  Given I am on the home page
  When I fill in "pac-input" with "University Station"
  And I wait for the map to move
  Then the map should be centered near "University Station"
