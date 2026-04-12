FactoryBot.define do
  factory :item do
    title { "Sample Marketplace Item" }
    price { 50 }
    state { "Brand New" }
    status { "available" }
    association :user
    association :college # This ensures the 'College must exist' validation passes
    
    # Optional: Default coordinates so the map doesn't crash in other tests
    latitude { 22.4192 }
    longitude { 114.2068 }
  end
end
