Feature: Homepage Listing Visibility
  As a student buyer
  I want to browse listings on the homepage
  So I can quickly find items to view

  Scenario: Viewing listing summary on the homepage
    Given I am on the home page
    Then I should see "listings"

  Scenario: Searching from the homepage
    Given I am on the home page
    When I fill in "query" with "chair"
    And I press "Search"
    Then I should see "listings"
