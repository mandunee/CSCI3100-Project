require 'rails_helper'

RSpec.describe LocationGeocoder, type: :service do
  describe '.set_coordinates' do
    let(:morningside) { College.find_or_create_by!(name: "Morningside College") }
    let(:unsupported) { College.find_or_create_by!(name: "Mars College") }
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
      # Start with Morningside
      item.college = morningside
      LocationGeocoder.set_coordinates(item)
      
      # Change to Shaw
      shaw = College.find_or_create_by!(name: "Shaw College")
      item.college = shaw
      LocationGeocoder.set_coordinates(item)
      
      expect(item.latitude).to eq(22.4261)
      expect(item.longitude).to eq(114.2065)
    end
  end
end
