# app/services/location_geocoder.rb
class LocationGeocoder
  COLLEGE_DATA = {
    "Morningside College" => { lat: 22.4213, lng: 114.2078 },
    "S.H. Ho College"     => { lat: 22.4183, lng: 114.2053 },
    "Lee Woo Sing College"=> { lat: 22.4276, lng: 114.2106 },
    "Wu Yee Sun College"  => { lat: 22.4272, lng: 114.2093 },
    "CW Chu College"      => { lat: 22.4253, lng: 114.2039 },
    "Shaw College"        => { lat: 22.4261, lng: 114.2065 },
    "United College"      => { lat: 22.4230, lng: 114.2070 },
    "New Asia College"    => { lat: 22.4250, lng: 114.2085 },
    "Chung Chi College"   => { lat: 22.4150, lng: 114.2080 }
  }.freeze

  def self.fallback_coordinates_for_user(user)
    return if user.blank?

    if user.hostel.present?
      return {
        lat: user.hostel.latitude.to_f,
        lng: user.hostel.longitude.to_f
      }
    end

    return unless user.college.present?

    COLLEGE_DATA[user.college.name]
  end

  def self.set_coordinates(item)
    coords = if item.user&.hostel.present?
      {
        lat: item.user.hostel.latitude.to_f,
        lng: item.user.hostel.longitude.to_f
      }
    elsif item.college.present?
      COLLEGE_DATA[item.college.name]
    end

    if coords
      item.latitude = coords[:lat]
      item.longitude = coords[:lng]
    end
  end
end
