# Seed colleges and hostels from centralized constants
load File.expand_path('../app/constants/hostel_coordinates.rb', __dir__)

# Create colleges
HostelCoordinates::COLLEGES.each_key do |college_name|
  College.find_or_create_by!(name: college_name)
end

puts "Seeded #{College.count} colleges!"

# Create college hostels
HostelCoordinates::HOSTELS.each do |college_name, hostels_list|
  college = College.find_by(name: college_name)

  hostels_list.each do |hostel_data|
    Hostel.find_or_create_by!(name: hostel_data[:name]) do |hostel|
      hostel.college = college
      hostel.latitude = hostel_data[:lat]
      hostel.longitude = hostel_data[:lng]
    end
  end
end

# Create postgraduate halls
HostelCoordinates::POSTGRADUATE_HALLS.each do |hostel_data|
  Hostel.find_or_create_by!(name: hostel_data[:name]) do |hostel|
    hostel.college = nil
    hostel.latitude = hostel_data[:lat]
    hostel.longitude = hostel_data[:lng]
  end
end

# Create international houses
HostelCoordinates::INTERNATIONAL_HOUSES.each do |hostel_data|
  Hostel.find_or_create_by!(name: hostel_data[:name]) do |hostel|
    hostel.college = nil
    hostel.latitude = hostel_data[:lat]
    hostel.longitude = hostel_data[:lng]
  end
end

puts "Seeded #{Hostel.count} hostels!"
