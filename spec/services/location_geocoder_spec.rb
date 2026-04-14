require 'rails_helper'

RSpec.describe LocationGeocoder, type: :service do
  describe '.set_coordinates' do
    let(:morningside) { College.find_or_create_by!(name: "Morningside College") }
    let(:unsupported) { College.find_or_create_by!(name: "Mars College") }
    let(:hostel) do
      Hostel.create!(
        name: "Sample Hostel",
        college: morningside,
        latitude: 22.419,
        longitude: 114.2103
      )
    end
    let(:item) { Item.new }

    it "assigns correct coordinates for a supported college" do
      item.college = morningside
      LocationGeocoder.set_coordinates(item)

      expect(item.latitude).to eq(22.4213)
      expect(item.longitude).to eq(114.2078)
    end

    it "does not crash and assigns nothing if college is nil" do
      item.college = nil
      LocationGeocoder.set_coordinates(item)

      expect(item.latitude).to be_nil
      expect(item.longitude).to be_nil
    end

    it "does not assign coordinates for an unsupported college name" do
      item.college = unsupported
      LocationGeocoder.set_coordinates(item)
      
      expect(item.latitude).to be_nil
      expect(item.longitude).to be_nil
    end

    it "updates coordinates when a college is changed" do
      item.college = morningside
      LocationGeocoder.set_coordinates(item)

      shaw = College.find_or_create_by!(name: "Shaw College")
      item.college = shaw
      LocationGeocoder.set_coordinates(item)

      expect(item.latitude).to eq(22.4261)
      expect(item.longitude).to eq(114.2065)
    end

    it "uses seller profile hostel coordinates when available" do
      seller = User.create!(
        email: "hostel-seller@example.com",
        password: "password",
        first_name: "Hostel",
        last_name: "Seller",
        college: morningside,
        hostel: hostel
      )
      item.college = morningside
      item.user = seller

      LocationGeocoder.set_coordinates(item)

      expect(item.latitude).to eq(22.419)
      expect(item.longitude).to eq(114.2103)
    end
  end

  describe '.fallback_coordinates_for_user' do
    let(:college) { College.find_or_create_by!(name: "Shaw College") }

    it "returns hostel coordinates when user has hostel" do
      hostel = Hostel.create!(
        name: "Kuo Mou Hall (High Block)",
        college: college,
        latitude: 22.4234,
        longitude: 114.2018
      )
      user = User.create!(
        email: "hostel-fallback@example.com",
        password: "password",
        first_name: "Hostel",
        last_name: "Fallback",
        college: college,
        hostel: hostel
      )

      coords = LocationGeocoder.fallback_coordinates_for_user(user)

      expect(coords).to eq({ lat: 22.4234, lng: 114.2018 })
    end

    it "falls back to college coordinates when hostel is missing" do
      user = User.create!(
        email: "college-fallback@example.com",
        password: "password",
        first_name: "College",
        last_name: "Fallback",
        college: college
      )

      coords = LocationGeocoder.fallback_coordinates_for_user(user)

      expect(coords).to eq({ lat: 22.4261, lng: 114.2065 })
    end
  end
end
