FactoryBot.define do
  factory :item do
    title { "Sample Marketplace Item" }
    price { 50 }
    state { "Brand New" }
    status { "Available" }
    association :user
    association :college # This ensures the 'College must exist' validation passes
    
    # Optional: Default coordinates so the map doesn't crash in other tests
    coordinates = HostelCoordinates::COLLEGES.fetch("Morningside College")
    latitude { coordinates[:lat] }
    longitude { coordinates[:lng] }
  end
end
