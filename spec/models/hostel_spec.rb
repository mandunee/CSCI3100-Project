require 'rails_helper'

RSpec.describe Hostel, type: :model do
  let(:college) { College.create!(name: 'Shaw College') }
  let(:kuo_mou_coords) { hostel_coordinates('Kuo Mou Hall (High Block)') }
  let(:i_house_coords) { hostel_coordinates('International House Block 1') }

  it 'is valid with a name and coordinates' do
    hostel = Hostel.new(name: 'Kuo Mou Hall (High Block)', college: college, latitude: kuo_mou_coords[:lat], longitude: kuo_mou_coords[:lng])
    expect(hostel).to be_valid
  end

  it 'allows university accommodation without college' do
    hostel = Hostel.new(name: 'International House Block 1', college: nil, latitude: i_house_coords[:lat], longitude: i_house_coords[:lng])
    expect(hostel).to be_valid
  end

  it 'is invalid without coordinates' do
    hostel = Hostel.new(name: 'No Coordinates Hostel', college: college)
    expect(hostel).not_to be_valid
  end

  it 'belongs to college optionally' do
    expect(Hostel.reflect_on_association(:college).macro).to eq(:belongs_to)
  end
end
