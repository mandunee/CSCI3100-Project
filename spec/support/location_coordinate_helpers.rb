module LocationCoordinateHelpers
  def college_coordinates(college_name)
    HostelCoordinates::COLLEGES.fetch(college_name)
  end

  def hostel_coordinates(hostel_name)
    all_hostels = HostelCoordinates::HOSTELS.values.flatten +
                  HostelCoordinates::POSTGRADUATE_HALLS +
                  HostelCoordinates::INTERNATIONAL_HOUSES

    match = all_hostels.find { |entry| entry[:name] == hostel_name }
    raise KeyError, "Unknown hostel coordinate for: #{hostel_name}" unless match

    { lat: match[:lat], lng: match[:lng] }
  end
end

RSpec.configure do |config|
  config.include LocationCoordinateHelpers
end
