colleges = [
  "Chung Chi College", "New Asia College", "United College", "Shaw College",
  "Morningside College", "S. H. Ho College", "CW Chu College",
  "Wu Yee Sun College", "Lee Woo Sing College"
]

colleges.each do |college_name|
  College.find_or_create_by!(name: college_name)
end

puts "Seeded #{College.count} colleges!"

if Rails.env.development?
  dummy_user = User.find_or_create_by!(email: "test@link.cuhk.edu.hk") do |u|
    u.password = "password"
    u.first_name = "test"
    u.last_name = "user"
    u.college = College.first
  end

  sample_college = College.first

  item_list = [
    { title: "laptop", price: 3000, description: "macbook" },
    { title: "textbook", price: 100, description: "ugfn textbook" }
  ]

  item_list.each do |item_data|
    Item.find_or_create_by!(title: item_data[:title]) do |item|
      item.price = item_data[:price]
      item.description = item_data[:description]
      item.college = sample_college
      item.user = dummy_user
      item.status = "available"
      item.state = Item::VALID_STATES.include?(item_data[:state]) ? item_data[:state] : "Good"
    end
  end

  puts "Seeded #{Item.count} items!"
end
