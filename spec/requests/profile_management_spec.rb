require 'rails_helper'

RSpec.describe 'ProfileManagement', type: :request do
  let(:college) { College.create!(name: 'Shaw College') }
  let(:user) do
    User.create!(
      first_name: 'John',
      last_name: 'Doe',
      email: 'john.request@link.cuhk.edu.hk',
      password: 'password123',
      college: college
    )
  end

  before do
    sign_in user
  end

  describe 'PUT /users' do
    it 'updates college with current password confirmation' do
      new_college = College.create!(name: 'New Asia College')

      put user_registration_path, params: {
        user: {
          college_id: new_college.id,
          current_password: 'password123'
        }
      }

      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Your account has been updated successfully.')

      user.reload
      expect(user.college_id).to eq(new_college.id)
    end

    it 'updates first name, last name, and email with current password confirmation' do
      put user_registration_path, params: {
        user: {
          first_name: 'Johnny',
          last_name: 'Doeman',
          email: 'johnny.request@link.cuhk.edu.hk',
          current_password: 'password123'
        }
      }

      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Your account has been updated successfully.')

      user.reload
      expect(user.first_name).to eq('Johnny')
      expect(user.last_name).to eq('Doeman')
      expect(user.email).to eq('johnny.request@link.cuhk.edu.hk')
    end

    it 'rejects changes when current password is missing' do
      original_email = user.email

      put user_registration_path, params: {
        user: {
          first_name: 'Invalid',
          email: 'invalid.request@link.cuhk.edu.hk',
          current_password: ''
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Current password")

      user.reload
      expect(user.first_name).to eq('John')
      expect(user.email).to eq(original_email)
    end

    it 'updates password when current password confirmation is provided' do
      put user_registration_path, params: {
        user: {
          password: 'newpassword123',
          password_confirmation: 'newpassword123',
          current_password: 'password123'
        }
      }

      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Your account has been updated successfully.')

      user.reload
      expect(user.valid_password?('newpassword123')).to be(true)
      expect(user.valid_password?('password123')).to be(false)
    end

    it 'rejects updates when first name is too long' do
      put user_registration_path, params: {
        user: {
          first_name: 'N' * (User::NAME_MAX_LENGTH + 1),
          current_password: 'password123'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('First name is too long')

      user.reload
      expect(user.first_name).to eq('John')
    end

    it 'rejects updates when email is too long' do
      too_long_email = "#{'e' * 250}@a.com"

      put user_registration_path, params: {
        user: {
          email: too_long_email,
          current_password: 'password123'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Email is too long')

      user.reload
      expect(user.email).to eq('john.request@link.cuhk.edu.hk')
    end

    it 'rejects password update when confirmation does not match' do
      put user_registration_path, params: {
        user: {
          password: 'newpassword123',
          password_confirmation: 'differentpassword123',
          current_password: 'password123'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to match(/Password confirmation doesn(?:'|&#39;)t match Password/)

      user.reload
      expect(user.valid_password?('password123')).to be(true)
    end
  end
end
