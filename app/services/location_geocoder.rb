# app/services/location_geocoder.rb
class LocationGeocoder
  def self.fallback_coordinates_for_user(user)
    return if user.blank?

    if user.hostel.present?
      return {
        lat: user.hostel.latitude.to_f,
        lng: user.hostel.longitude.to_f
      }
    end

    return unless user.college.present?

    HostelCoordinates::COLLEGES[user.college.name]
  end

  def self.set_coordinates(item)
    coords = if item.user&.hostel.present?
      {
        lat: item.user.hostel.latitude.to_f,
        lng: item.user.hostel.longitude.to_f
      }
    elsif item.college.present?
      HostelCoordinates::COLLEGES[item.college.name]
    end

    if coords
      item.latitude = coords[:lat]
      item.longitude = coords[:lng]
    end
  end
end
