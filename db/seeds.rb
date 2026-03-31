colleges = [
  "Chung Chi College", "New Asia College", "United College", "Shaw College",
  "Morningside College", "S. H. Ho College", "CW Chu College", 
  "Wu Yee Sun College", "Lee Woo Sing College"
]

colleges.each do |college_name|
  College.find_or_create_by!(name: college_name)
end

puts "Seeded #{College.count} colleges!"
