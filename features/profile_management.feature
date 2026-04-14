Feature: Profile Management
  As a signed-in student
  I want to update my profile details with password confirmation
  So that my account settings stay secure and up to date

  Background:
    Given a registered user "John" "Doe" with email "john.profile@link.cuhk.edu.hk" and password "password123" at college "Shaw College" exists
    And I am signed in with email "john.profile@link.cuhk.edu.hk" and password "password123"

  Scenario: Access profile page from avatar beside log out
    When I click the profile avatar
    Then I should see "Profile Settings"

  Scenario: Profile form enforces input constraints
    When I click the profile avatar
    Then "First name" should have a max length of "50"
    And "Last name" should have a max length of "50"
    And "Email" should have a max length of "255"
    And "Current password" should be required

  Scenario: Update name and email with current password confirmation
    When I click the profile avatar
    And I fill in "First name" with "Johnny"
    And I fill in "Last name" with "Doeman"
    And I fill in "Email" with "johnny.doeman@link.cuhk.edu.hk"
    And I fill in "Current password" with "password123"
    And I press "Update"
    Then I should see "Your account has been updated successfully."

  Scenario: Reject profile changes when current password is missing
    When I click the profile avatar
    And I fill in "First name" with "Nope"
    And I fill in "Email" with "nope@link.cuhk.edu.hk"
    And I press "Update"
    Then I should see either "Current password can't be blank" or "Current password is invalid"

  Scenario: Change password with current password confirmation
    When I click the profile avatar
    And I fill in "Password" with "newpassword123"
    And I fill in "Password confirmation" with "newpassword123"
    And I fill in "Current password" with "password123"
    And I press "Update"
    Then I should see "Your account has been updated successfully."
    When I press "Log Out"
    And I follow "Sign In"
    And I fill in "Email" with "john.profile@link.cuhk.edu.hk"
    And I fill in "Password" with "newpassword123"
    And I press "Log in"
    Then I should see "Signed in successfully."
