colleges = [
  "Chung Chi College", "New Asia College", "United College", "Shaw College",
  "Morningside College", "S.H. Ho College", "CW Chu College",
  "Wu Yee Sun College", "Lee Woo Sing College"
]

colleges.each do |college_name|
  College.find_or_create_by!(name: college_name)
end

puts "Seeded #{College.count} colleges!"

hostels = [
  # Chung Chi College
  { name: "Hua Lien Tang", college_name: "Chung Chi College", latitude: 22.4140, longitude: 114.2096 },
  { name: "Lee Shu Pui Hall", college_name: "Chung Chi College", latitude: 22.4162, longitude: 114.2103 },
  { name: "Madam S.H. Ho Hall", college_name: "Chung Chi College", latitude: 22.4175, longitude: 114.2112 },
  { name: "Ming Hua Tang", college_name: "Chung Chi College", latitude: 22.4151, longitude: 114.2088 },
  { name: "Pentecostal Mission Hall (High Block)", college_name: "Chung Chi College", latitude: 22.4168, longitude: 114.2110 },
  { name: "Pentecostal Mission Hall (Low Block)", college_name: "Chung Chi College", latitude: 22.4167, longitude: 114.2107 },
  { name: "Theology Building", college_name: "Chung Chi College", latitude: 22.4142, longitude: 114.2107 },
  { name: "Wen Chih Tang", college_name: "Chung Chi College", latitude: 22.4158, longitude: 114.2092 },
  { name: "Wen Lin Tang", college_name: "Chung Chi College", latitude: 22.4137, longitude: 114.2094 },
  { name: "Ying Lin Tang", college_name: "Chung Chi College", latitude: 22.4152, longitude: 114.2085 },

  # New Asia College
  { name: "Chih Hsing Hall", college_name: "New Asia College", latitude: 22.4214, longitude: 114.2097 },
  { name: "Daisy Li Hall", college_name: "New Asia College", latitude: 22.4217, longitude: 114.2094 },
  { name: "Grace Tien Hall", college_name: "New Asia College", latitude: 22.4213, longitude: 114.2092 },
  { name: "Mei Yun Tang", college_name: "New Asia College", latitude: 22.4211, longitude: 114.2095 },
  { name: "Xuesi Hall", college_name: "New Asia College", latitude: 22.4211, longitude: 114.2091 },

  # United College
  { name: "Adam Schall Residence", college_name: "United College", latitude: 22.4211, longitude: 114.2052 },
  { name: "Bethlehem Hall", college_name: "United College", latitude: 22.4213, longitude: 114.2045 },
  { name: "Chan Chun Ha Hostel", college_name: "United College", latitude: 22.4221, longitude: 114.2041 },
  { name: "Choi Kai Yau Residence", college_name: "United College", latitude: 22.4217, longitude: 114.2056 },
  { name: "Hang Seng Hall", college_name: "United College", latitude: 22.4219, longitude: 114.2046 },

  # Shaw College
  { name: "Kuo Mou Hall (High Block)", college_name: "Shaw College", latitude: 22.4234, longitude: 114.2018 },
  { name: "Kuo Mou Hall (Low Block)", college_name: "Shaw College", latitude: 22.4232, longitude: 114.2017 },
  { name: "Student Hostel II (Yat Sen Hall)", college_name: "Shaw College", latitude: 22.4227, longitude: 114.2023 },
  { name: "Student Hostel II (Low Block)", college_name: "Shaw College", latitude: 22.4225, longitude: 114.2024 },

  # Morningside College
  { name: "Maurice R. Greenberg Building", college_name: "Morningside College", latitude: 22.4190, longitude: 114.2103 },
  { name: "Tower Block", college_name: "Morningside College", latitude: 22.4188, longitude: 114.2102 },

  # S.H. Ho College
  { name: "Ho Tim Hall", college_name: "S.H. Ho College", latitude: 22.4181, longitude: 114.2092 },
  { name: "Lee Quo Wei Hall", college_name: "S.H. Ho College", latitude: 22.4179, longitude: 114.2093 },

  # CW Chu College
  { name: "Ina Ho Chan Un Chan Building", college_name: "CW Chu College", latitude: 22.4262, longitude: 114.2066 },
  { name: "Marina Tse Chu Building", college_name: "CW Chu College", latitude: 22.4264, longitude: 114.2068 },
  { name: "Feng Yu Building", college_name: "CW Chu College", latitude: 22.4263, longitude: 114.2067 },

  # Wu Yee Sun College
  { name: "Wu Yee Sun: East Block", college_name: "Wu Yee Sun College", latitude: 22.4226, longitude: 114.2008 },
  { name: "Wu Yee Sun: West Block", college_name: "Wu Yee Sun College", latitude: 22.4225, longitude: 114.2005 },

  # Lee Woo Sing College
  { name: "Dorothy & Ti-Hua KOO Building (South)", college_name: "Lee Woo Sing College", latitude: 22.4221, longitude: 114.2006 },
  { name: "North Block", college_name: "Lee Woo Sing College", latitude: 22.4223, longitude: 114.2004 },

  # Postgraduate halls (university accommodations)
  { name: "Jockey Club Postgraduate Hall 1", college_name: nil, latitude: 22.4203, longitude: 114.2120 },
  { name: "Chiangs Building (PGH 2)", college_name: nil, latitude: 22.4201, longitude: 114.2106 },
  { name: "Inter-University Hall (PGH 3)", college_name: nil, latitude: 22.4199, longitude: 114.2107 },
  { name: "Postgraduate Hall No. 4", college_name: nil, latitude: 22.4238, longitude: 114.2049 },
  { name: "Postgraduate Hall No. 5", college_name: nil, latitude: 22.4243, longitude: 114.2050 },
  { name: "Postgraduate Hall No. 6", college_name: nil, latitude: 22.4246, longitude: 114.2052 },
  { name: "Jockey Club Postgraduate Hall 2", college_name: nil, latitude: 22.4266, longitude: 114.2074 },
  { name: "Jockey Club Postgraduate Hall 3", college_name: nil, latitude: 22.4268, longitude: 114.2076 },

  # International houses (university accommodations)
  { name: "International House Block 1", college_name: nil, latitude: 22.4232, longitude: 114.2044 },
  { name: "International House Block 2", college_name: nil, latitude: 22.4234, longitude: 114.2045 },
  { name: "International House Block 3", college_name: nil, latitude: 22.4201, longitude: 114.2077 },
  { name: "International House Block 4", college_name: nil, latitude: 22.4202, longitude: 114.2079 },
  { name: "International House Block 5", college_name: nil, latitude: 22.4203, longitude: 114.2081 }
]

hostels.each do |hostel_data|
  college = hostel_data[:college_name].present? ? College.find_by(name: hostel_data[:college_name]) : nil

  Hostel.find_or_create_by!(name: hostel_data[:name]) do |hostel|
    hostel.college = college
    hostel.latitude = hostel_data[:latitude]
    hostel.longitude = hostel_data[:longitude]
  end
end

puts "Seeded #{Hostel.count} hostels!"
