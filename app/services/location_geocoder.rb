# app/services/location_geocoder.rb
class LocationGeocoder
  COLLEGE_DATA = {
    "Morningside College" => { lat: 22.4213, lng: 114.2078 },
    "S.H. Ho College"     => { lat: 22.4205, lng: 114.2075 },
    "Lee Woo Sing College"=> { lat: 22.4276, lng: 114.2106 },
    "Wu Yee Sun College"  => { lat: 22.4272, lng: 114.2093 },
    "Shaw College"        => { lat: 22.4261, lng: 114.2065 },
    "United College"      => { lat: 22.4230, lng: 114.2070 },
    "New Asia College"    => { lat: 22.4250, lng: 114.2085 },
    "Chung Chi College"   => { lat: 22.4150, lng: 114.2080 }
  }.freeze

  def self.set_coordinates(item)
    return unless item.college.present?
    
    coords = COLLEGE_DATA[item.college.name]
    if coords
      item.latitude = coords[:lat]
      item.longitude = coords[:lng]
    end
  end
end
