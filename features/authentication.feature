Feature: User Authentication
  As a student
  I want to sign up for an account using my email and college
  So that I can securely buy and sell items within my community

  Scenario: Successful Sign Up
    Given the following college exists: "Shaw College"
    And I am on the home page
    When I follow "Sign Up"
    And I fill in "First name" with "John"
    And I fill in "Last name" with "Doe"
    And I fill in "Email" with "john.doe@link.cuhk.edu.hk"
    And I fill in "Password" with "password123"
    And I fill in "Password confirmation" with "password123"
    And I select "Shaw College" from "College"
    And I press "Sign up"
    Then I should see "Welcome! You have signed up successfully."

  Scenario: Sign Up form enforces max length for first name and email
    Given the following college exists: "Shaw College"
    And I am on the home page
    When I follow "Sign Up"
    Then "First name" should have a max length of "50"
    And "Last name" should have a max length of "50"
    And "Email" should have a max length of "255"

  Scenario: Sign Up fails when password confirmation does not match
    Given the following college exists: "Shaw College"
    And I am on the home page
    When I follow "Sign Up"
    And I fill in "First name" with "John"
    And I fill in "Last name" with "Doe"
    And I fill in "Email" with "john.mismatch@link.cuhk.edu.hk"
    And I fill in "Password" with "password123"
    And I fill in "Password confirmation" with "password456"
    And I select "Shaw College" from "College"
    And I press "Sign up"
    Then I should see "Password confirmation doesn't match Password"
