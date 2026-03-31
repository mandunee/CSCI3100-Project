Feature: Home Page Navigation
  As a student (buyer or seller)
  I want to see a navigation bar and a welcoming home page
  So that I can access the marketplace features easily

  Scenario: Viewing the Home Page
    Given I am on the home page
    Then I should see "CUHK Second-hand Marketplace"
    And I should see a navigation link to "Marketplace"
    And I should see a navigation link to "Messages"
