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

    it 'updates hostel with current password confirmation' do
      kuo_mou_coords = hostel_coordinates('Kuo Mou Hall (High Block)')
      hostel = Hostel.create!(
        name: 'Kuo Mou Hall (High Block)',
        college: college,
        latitude: kuo_mou_coords[:lat],
        longitude: kuo_mou_coords[:lng]
      )

      put user_registration_path, params: {
        user: {
          hostel_id: hostel.id,
          current_password: 'password123'
        }
      }

      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Your account has been updated successfully.')

      user.reload
      expect(user.hostel_id).to eq(hostel.id)
    end

    it 'rejects hostel from a different college' do
      other_college = College.create!(name: 'New Asia College')
      xuesi_coords = hostel_coordinates('Xuesi Hall')
      other_hostel = Hostel.create!(
        name: 'Xuesi Hall',
        college: other_college,
        latitude: xuesi_coords[:lat],
        longitude: xuesi_coords[:lng]
      )

      put user_registration_path, params: {
        user: {
          hostel_id: other_hostel.id,
          current_password: 'password123'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Hostel must belong to your college or be a university accommodation')

      user.reload
      expect(user.hostel_id).to be_nil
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

  describe 'DELETE /users' do
    it 'deletes account without crashing when associated records exist' do
      buyer = User.create!(
        first_name: 'Buyer',
        last_name: 'User',
        email: 'buyer.request@link.cuhk.edu.hk',
        password: 'password123',
        college: college
      )

      item = Item.create!(
        title: 'Desk lamp',
        description: 'Warm light desk lamp',
        state: 'Good',
        price: 120,
        user: user,
        college: college
      )

      chat_room = ChatRoom.create!(
        item: item,
        buyer: buyer,
        seller: user
      )

      message = Message.create!(
        content: 'Interested in this item',
        user: user,
        chat_room: chat_room
      )

      expect do
        delete user_registration_path
      end.to change(User, :count).by(-1)

      expect(response).to redirect_to(root_path)
      expect(User.exists?(user.id)).to be(false)
      expect(Item.exists?(item.id)).to be(false)
      expect(ChatRoom.exists?(chat_room.id)).to be(false)
      expect(Message.exists?(message.id)).to be(false)
    end
  end
end
