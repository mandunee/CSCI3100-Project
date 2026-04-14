require 'rails_helper'

RSpec.describe Hostel, type: :model do
  let(:college) { College.create!(name: 'Shaw College') }

  it 'is valid with a name and coordinates' do
    hostel = Hostel.new(name: 'Kuo Mou Hall (High Block)', college: college, latitude: 22.4234, longitude: 114.2018)
    expect(hostel).to be_valid
  end

  it 'allows university accommodation without college' do
    hostel = Hostel.new(name: 'International House Block 1', college: nil, latitude: 22.4232, longitude: 114.2044)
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
