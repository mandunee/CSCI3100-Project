require 'rails_helper'

RSpec.describe LocationGeocoder, type: :service do
  describe '.set_coordinates' do
    let(:morningside) { College.find_or_create_by!(name: "Morningside College") }
    let(:morningside_coords) { college_coordinates("Morningside College") }
    let(:shaw_coords) { college_coordinates("Shaw College") }
    let(:unsupported) { College.find_or_create_by!(name: "Mars College") }
    let(:hostel) do
      Hostel.create!(
        name: "Sample Hostel",
        college: morningside,
        latitude: morningside_coords[:lat],
        longitude: morningside_coords[:lng]
      )
    end
    let(:item) { Item.new }

    it "assigns correct coordinates for a supported college" do
      item.college = morningside
      LocationGeocoder.set_coordinates(item)

      expect(item.latitude).to eq(morningside_coords[:lat])
      expect(item.longitude).to eq(morningside_coords[:lng])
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

      expect(item.latitude).to eq(shaw_coords[:lat])
      expect(item.longitude).to eq(shaw_coords[:lng])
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

      expect(item.latitude).to eq(morningside_coords[:lat])
      expect(item.longitude).to eq(morningside_coords[:lng])
    end
  end

  describe '.fallback_coordinates_for_user' do
    let(:college) { College.find_or_create_by!(name: "Shaw College") }
    let(:shaw_coords) { college_coordinates("Shaw College") }
    let(:kuo_mou_coords) { hostel_coordinates("Kuo Mou Hall (High Block)") }

    it "returns hostel coordinates when user has hostel" do
      hostel = Hostel.create!(
        name: "Kuo Mou Hall (High Block)",
        college: college,
        latitude: kuo_mou_coords[:lat],
        longitude: kuo_mou_coords[:lng]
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

      expect(coords).to eq(kuo_mou_coords)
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

      expect(coords).to eq(shaw_coords)
    end
  end
end
