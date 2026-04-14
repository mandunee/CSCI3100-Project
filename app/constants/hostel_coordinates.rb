module HostelCoordinates
  # College center coordinates (fallback positions)
  COLLEGES = {
    "Morningside College" => { lat: 22.4191, lng: 114.2104 },
    "S.H. Ho College"     => { lat: 22.4185, lng: 114.2102 },
    "Lee Woo Sing College" => { lat: 22.4225, lng: 114.2044 },
    "Wu Yee Sun College"  => { lat: 22.4221, lng: 114.2026 },
    "CW Chu College"      => { lat: 22.4253, lng: 114.2065 },
    "Shaw College"        => { lat: 22.4227, lng: 114.2016 },
    "United College"      => { lat: 22.4216, lng: 114.2052 },
    "New Asia College"    => { lat: 22.4210, lng: 114.2090 },
    "Chung Chi College"   => { lat: 22.4166, lng: 114.2086 }
  }.freeze

  HOSTELS = {
    "Chung Chi College" => [
      { name: "Hua Lien Tang", lat: 22.4171, lng: 114.2096 },
      { name: "Lee Shu Pui Hall", lat: 22.4170, lng: 114.2110 },
      { name: "Madam S.H. Ho Hall", lat: 22.4175, lng: 114.2112 },
      { name: "Ming Hua Tang", lat: 22.4174, lng: 114.2103 },
      { name: "Pentecostal Mission Hall (High Block)", lat: 22.4185, lng: 114.2093 },
      { name: "Pentecostal Mission Hall (Low Block)", lat: 22.4188, lng: 114.2098 },
      { name: "Theology Building", lat: 22.4174, lng: 114.2063 },
      { name: "Wen Chih Tang", lat: 22.4174, lng: 114.2117 },
      { name: "Wen Lin Tang", lat: 22.4133, lng: 114.2077 },
      { name: "Ying Lin Tang", lat: 22.4166, lng: 114.2106 }
    ],
    "New Asia College" => [
      { name: "Chih Hsing Hall", lat: 22.4212, lng: 114.2100 },
      { name: "Daisy Li Hall", lat: 22.4212, lng: 114.2106 },
      { name: "Grace Tien Hall", lat: 22.4216, lng: 114.2105 },
      { name: "Mei Yun Tang", lat: 22.4203, lng: 114.2085 },
      { name: "Xuesi Hall", lat: 22.4216, lng: 114.2095 }
    ],
    "United College" => [
      { name: "Adam Schall Residence", lat: 22.4219, lng: 114.2056 },
      { name: "Bethlehem Hall", lat: 22.4215, lng: 114.2062 },
      { name: "Chan Chun Ha Hostel", lat: 22.4220, lng: 114.2049 },
      { name: "Choi Kai Yau Residence", lat: 22.4205, lng: 114.2045 },
      { name: "Hang Seng Hall", lat: 22.4229, lng: 114.2049 }
    ],
    "Shaw College" => [
      { name: "Kuo Mou Hall (Low Block)", lat: 22.4225, lng: 114.2010 },
      { name: "Kuo Mou Hall (High Block)", lat: 22.4225, lng: 114.2010 },
      { name: "Student Hostel II (Yat Sen Hall)", lat: 22.4231, lng: 114.2012 },
      { name: "Student Hostel II (Low Block)", lat: 22.4237, lng: 114.2010 }
    ],
    "Morningside College" => [
      { name: "Maurice R. Greenberg Building", lat: 22.4191, lng: 114.2104 }
    ],
    "S.H. Ho College" => [
      { name: "Ho Tim Hall", lat: 22.4186, lng: 114.2102 },
      { name: "Lee Quo Wei Hall", lat: 22.4183, lng: 114.2098 }
    ],
    "CW Chu College" => [
      { name: "Ina Ho Chan Un Chan Building", lat: 22.4252, lng: 114.2066 },
      { name: "Marina Tse Chu Building", lat: 22.4253, lng: 114.2062 },
      { name: "Feng Yu Building", lat: 22.4252, lng: 114.2064 }
    ],
    "Lee Woo Sing College" => [
      { name: "Dorothy & Ti-Hua KOO Building (South)", lat: 22.4221, lng: 114.2006 },
      { name: "North Block", lat: 22.4222, lng: 114.2041 }
    ],
    "Wu Yee Sun College" => [
      { name: "Wu Yee Sun: East Block", lat: 22.4223, lng: 114.2024 },
      { name: "Wu Yee Sun: West Block", lat: 22.4222, lng: 114.2028 }
    ]
  }.freeze

  # University accommodations (no college affiliation)
  POSTGRADUATE_HALLS = [
    { name: "Jockey Club Postgraduate Hall 1", lat: 22.4202, lng: 114.2119 },
    { name: "Chiangs Building (PGH 2)", lat: 22.4260, lng: 114.2062 },
    { name: "Inter-University Hall (PGH 3)", lat: 22.4259, lng: 114.2058 },
    { name: "Postgraduate Hall No. 4", lat: 22.4238, lng: 114.2048 },
    { name: "Postgraduate Hall No. 5", lat: 22.4243, lng: 114.2050 },
    { name: "Postgraduate Hall No. 6", lat: 22.4245, lng: 114.2046 }
  ].freeze

  INTERNATIONAL_HOUSES = [
    { name: "International House Block 1", lat: 22.4232, lng: 114.2044 },
    { name: "International House Block 2", lat: 22.4234, lng: 114.2045 },
    { name: "International House Block 3", lat: 22.4200, lng: 114.2101 },
    { name: "International House Block 4", lat: 22.4198, lng: 114.2098 },
    { name: "International House Block 5", lat: 22.4197, lng: 114.2095 }
  ].freeze
end
