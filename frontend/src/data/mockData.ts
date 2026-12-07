export type RiskLevel = 'Low' | 'Moderate' | 'High' | 'Critical';
export type RegionZone = 'Western Himalayas' | 'North-East' | 'Western Ghats' | 'Eastern Ghats';

export interface LocationData {
  id: string;
  name: string;
  state: string;
  region: RegionZone;
  lat: number;
  lng: number;
  riskScore: number;
  riskLevel: RiskLevel;
  rainfall24h: number; // mm
  soilMoisture: number; // %
  slope: number; // degrees
  elevation: number; // meters MSL
  historicalIncidents: number;
  nearbyRoads: number;
  lastUpdated: string;
  roadStatus: 'Open' | 'Restricted' | 'Blocked';
  criticalCorridor?: string;
}

export const riskLocations: LocationData[] = [
  // ==========================================
  // WESTERN HIMALAYAS (Uttarakhand, HP, J&K)
  // ==========================================
  {
    id: 'IND-WH-001',
    name: 'Joshimath (Chamoli)',
    state: 'Uttarakhand',
    region: 'Western Himalayas',
    lat: 30.5526,
    lng: 79.5630,
    riskScore: 96,
    riskLevel: 'Critical',
    rainfall24h: 172,
    soilMoisture: 89,
    slope: 38,
    elevation: 1890,
    historicalIncidents: 24,
    nearbyRoads: 2,
    lastUpdated: 'Just now',
    roadStatus: 'Blocked',
    criticalCorridor: 'Badrinath National Highway NH-07'
  },
  {
    id: 'IND-WH-002',
    name: 'Kedarnath / Rudraprayag',
    state: 'Uttarakhand',
    region: 'Western Himalayas',
    lat: 30.7346,
    lng: 79.0669,
    riskScore: 92,
    riskLevel: 'Critical',
    rainfall24h: 185,
    soilMoisture: 91,
    slope: 44,
    elevation: 3584,
    historicalIncidents: 19,
    nearbyRoads: 1,
    lastUpdated: '3 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Kedarnath Yatra Route NH-107'
  },
  {
    id: 'IND-WH-003',
    name: 'Shimla (Summer Hill & Tutikandi)',
    state: 'Himachal Pradesh',
    region: 'Western Himalayas',
    lat: 31.1048,
    lng: 77.1734,
    riskScore: 84,
    riskLevel: 'High',
    rainfall24h: 125,
    soilMoisture: 82,
    slope: 35,
    elevation: 2276,
    historicalIncidents: 14,
    nearbyRoads: 4,
    lastUpdated: '7 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Shimla-Kalka Highway NH-05'
  },
  {
    id: 'IND-WH-004',
    name: 'Kullu - Manali (Beas Basin)',
    state: 'Himachal Pradesh',
    region: 'Western Himalayas',
    lat: 32.2432,
    lng: 77.1892,
    riskScore: 89,
    riskLevel: 'High',
    rainfall24h: 148,
    soilMoisture: 85,
    slope: 39,
    elevation: 2050,
    historicalIncidents: 16,
    nearbyRoads: 2,
    lastUpdated: '12 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Manali-Leh Highway NH-03'
  },
  {
    id: 'IND-WH-005',
    name: 'Ramban (Panthyal / Khooni Nala)',
    state: 'Jammu & Kashmir',
    region: 'Western Himalayas',
    lat: 33.2427,
    lng: 75.1951,
    riskScore: 95,
    riskLevel: 'Critical',
    rainfall24h: 168,
    soilMoisture: 94,
    slope: 42,
    elevation: 1156,
    historicalIncidents: 31,
    nearbyRoads: 1,
    lastUpdated: '2 minutes ago',
    roadStatus: 'Blocked',
    criticalCorridor: 'Jammu-Srinagar Highway NH-44'
  },
  {
    id: 'IND-WH-006',
    name: 'Nainital (Balia Ravine)',
    state: 'Uttarakhand',
    region: 'Western Himalayas',
    lat: 29.3919,
    lng: 79.4542,
    riskScore: 78,
    riskLevel: 'High',
    rainfall24h: 98,
    soilMoisture: 76,
    slope: 32,
    elevation: 2084,
    historicalIncidents: 9,
    nearbyRoads: 3,
    lastUpdated: '15 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Kathgodam-Nainital Road NH-109'
  },
  {
    id: 'IND-WH-007',
    name: 'Kinnaur (Nigulsari / Reckong Peo)',
    state: 'Himachal Pradesh',
    region: 'Western Himalayas',
    lat: 31.5404,
    lng: 78.2758,
    riskScore: 91,
    riskLevel: 'Critical',
    rainfall24h: 154,
    soilMoisture: 87,
    slope: 46,
    elevation: 2290,
    historicalIncidents: 21,
    nearbyRoads: 1,
    lastUpdated: '5 minutes ago',
    roadStatus: 'Blocked',
    criticalCorridor: 'Hindustan-Tibet Road NH-05'
  },
  {
    id: 'IND-WH-008',
    name: 'Uttarkashi (Bhagirathi Valley)',
    state: 'Uttarakhand',
    region: 'Western Himalayas',
    lat: 30.7268,
    lng: 78.4354,
    riskScore: 75,
    riskLevel: 'High',
    rainfall24h: 88,
    soilMoisture: 71,
    slope: 30,
    elevation: 1158,
    historicalIncidents: 11,
    nearbyRoads: 2,
    lastUpdated: '25 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Gangotri Highway NH-34'
  },

  // ==========================================
  // WESTERN GHATS & KONKAN (Kerala, Maharashtra, Karnataka, TN, Goa)
  // ==========================================
  {
    id: 'IND-WG-001',
    name: 'Wayanad (Chooralmala / Meppadi)',
    state: 'Kerala',
    region: 'Western Ghats',
    lat: 11.5543,
    lng: 76.1340,
    riskScore: 98,
    riskLevel: 'Critical',
    rainfall24h: 210,
    soilMoisture: 96,
    slope: 41,
    elevation: 780,
    historicalIncidents: 28,
    nearbyRoads: 2,
    lastUpdated: 'Just now',
    roadStatus: 'Blocked',
    criticalCorridor: 'Meppadi-Chooralmala Ghat Road'
  },
  {
    id: 'IND-WG-002',
    name: 'Idukki (Munnar / Gap Road)',
    state: 'Kerala',
    region: 'Western Ghats',
    lat: 10.0889,
    lng: 77.0595,
    riskScore: 88,
    riskLevel: 'High',
    rainfall24h: 145,
    soilMoisture: 84,
    slope: 36,
    elevation: 1532,
    historicalIncidents: 17,
    nearbyRoads: 2,
    lastUpdated: '8 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Kochi-Dhanushkodi Highway NH-85'
  },
  {
    id: 'IND-WG-003',
    name: 'Raigad (Irshalwadi / Mahad)',
    state: 'Maharashtra',
    region: 'Western Ghats',
    lat: 18.9167,
    lng: 73.2333,
    riskScore: 93,
    riskLevel: 'Critical',
    rainfall24h: 178,
    soilMoisture: 93,
    slope: 43,
    elevation: 620,
    historicalIncidents: 18,
    nearbyRoads: 1,
    lastUpdated: '4 minutes ago',
    roadStatus: 'Blocked',
    criticalCorridor: 'Mumbai-Goa Highway NH-66'
  },
  {
    id: 'IND-WG-004',
    name: 'Pune Ghats (Malin / Ambegaon)',
    state: 'Maharashtra',
    region: 'Western Ghats',
    lat: 19.1600,
    lng: 73.6800,
    riskScore: 86,
    riskLevel: 'High',
    rainfall24h: 135,
    soilMoisture: 86,
    slope: 37,
    elevation: 850,
    historicalIncidents: 15,
    nearbyRoads: 2,
    lastUpdated: '14 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Dimbhe-Ahupe Ghat Route'
  },
  {
    id: 'IND-WG-005',
    name: 'Mahabaleshwar (Sahyadri Crest)',
    state: 'Maharashtra',
    region: 'Western Ghats',
    lat: 17.9237,
    lng: 73.6586,
    riskScore: 81,
    riskLevel: 'High',
    rainfall24h: 160,
    soilMoisture: 80,
    slope: 31,
    elevation: 1353,
    historicalIncidents: 10,
    nearbyRoads: 3,
    lastUpdated: '18 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Ambenali Ghat Road SH-72'
  },
  {
    id: 'IND-WG-006',
    name: 'Kodagu / Coorg (Madikeri Slopes)',
    state: 'Karnataka',
    region: 'Western Ghats',
    lat: 12.4244,
    lng: 75.7382,
    riskScore: 85,
    riskLevel: 'High',
    rainfall24h: 138,
    soilMoisture: 83,
    slope: 33,
    elevation: 1150,
    historicalIncidents: 13,
    nearbyRoads: 3,
    lastUpdated: '11 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Mangalore-Mysore Highway NH-275'
  },
  {
    id: 'IND-WG-007',
    name: 'Sakleshpur (Shiradi Ghat)',
    state: 'Karnataka',
    region: 'Western Ghats',
    lat: 12.8953,
    lng: 75.7877,
    riskScore: 87,
    riskLevel: 'High',
    rainfall24h: 142,
    soilMoisture: 85,
    slope: 35,
    elevation: 956,
    historicalIncidents: 16,
    nearbyRoads: 2,
    lastUpdated: '9 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Bangalore-Mangalore Highway NH-75'
  },
  {
    id: 'IND-WG-008',
    name: 'Nilgiris (Ooty & Coonoor Ghats)',
    state: 'Tamil Nadu',
    region: 'Western Ghats',
    lat: 11.4102,
    lng: 76.6950,
    riskScore: 83,
    riskLevel: 'High',
    rainfall24h: 118,
    soilMoisture: 79,
    slope: 34,
    elevation: 2240,
    historicalIncidents: 12,
    nearbyRoads: 3,
    lastUpdated: '16 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Mettupalayam-Ooty Ghat NH-181'
  },
  {
    id: 'IND-WG-009',
    name: 'Valparai (Anamalai Hills)',
    state: 'Tamil Nadu',
    region: 'Western Ghats',
    lat: 10.3249,
    lng: 76.9558,
    riskScore: 76,
    riskLevel: 'High',
    rainfall24h: 112,
    soilMoisture: 74,
    slope: 29,
    elevation: 1193,
    historicalIncidents: 8,
    nearbyRoads: 2,
    lastUpdated: '22 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Pollachi-Valparai Hairpin Ghat'
  },
  {
    id: 'IND-WG-010',
    name: 'Lonavala-Khandala (Bhor Ghat)',
    state: 'Maharashtra',
    region: 'Western Ghats',
    lat: 18.7557,
    lng: 73.4091,
    riskScore: 72,
    riskLevel: 'Moderate',
    rainfall24h: 85,
    soilMoisture: 68,
    slope: 28,
    elevation: 622,
    historicalIncidents: 7,
    nearbyRoads: 5,
    lastUpdated: '20 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Mumbai-Pune Expressway'
  },

  // ==========================================
  // NORTH-EAST & EASTERN HIMALAYAS
  // ==========================================
  {
    id: 'IND-NE-001',
    name: 'Gangtok & Mangan (Teesta Basin)',
    state: 'Sikkim',
    region: 'North-East',
    lat: 27.3314,
    lng: 88.6138,
    riskScore: 94,
    riskLevel: 'Critical',
    rainfall24h: 175,
    soilMoisture: 91,
    slope: 44,
    elevation: 1650,
    historicalIncidents: 23,
    nearbyRoads: 1,
    lastUpdated: 'Just now',
    roadStatus: 'Blocked',
    criticalCorridor: 'Siliguri-Gangtok Highway NH-10'
  },
  {
    id: 'IND-NE-002',
    name: 'Darjeeling & Kalimpong',
    state: 'West Bengal',
    region: 'North-East',
    lat: 27.0410,
    lng: 88.2663,
    riskScore: 86,
    riskLevel: 'High',
    rainfall24h: 138,
    soilMoisture: 84,
    slope: 38,
    elevation: 2042,
    historicalIncidents: 15,
    nearbyRoads: 3,
    lastUpdated: '6 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Peshok Road & Rohini Ghat'
  },
  {
    id: 'IND-NE-003',
    name: 'Shillong & Cherrapunji (Sohra)',
    state: 'Meghalaya',
    region: 'North-East',
    lat: 25.5788,
    lng: 91.8933,
    riskScore: 88,
    riskLevel: 'High',
    rainfall24h: 165,
    soilMoisture: 86,
    slope: 34,
    elevation: 1496,
    historicalIncidents: 16,
    nearbyRoads: 3,
    lastUpdated: '10 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Guwahati-Shillong Expressway NH-06'
  },
  {
    id: 'IND-NE-004',
    name: 'Aizawl (Bawngkawn / Dawrpui)',
    state: 'Mizoram',
    region: 'North-East',
    lat: 23.7307,
    lng: 92.7173,
    riskScore: 93,
    riskLevel: 'Critical',
    rainfall24h: 182,
    soilMoisture: 93,
    slope: 42,
    elevation: 1132,
    historicalIncidents: 20,
    nearbyRoads: 2,
    lastUpdated: '3 minutes ago',
    roadStatus: 'Blocked',
    criticalCorridor: 'Silchar-Aizawl Highway NH-306'
  },
  {
    id: 'IND-NE-005',
    name: 'Tawang (Sela Pass Slope)',
    state: 'Arunachal Pradesh',
    region: 'North-East',
    lat: 27.5861,
    lng: 91.8596,
    riskScore: 87,
    riskLevel: 'High',
    rainfall24h: 128,
    soilMoisture: 85,
    slope: 41,
    elevation: 3048,
    historicalIncidents: 11,
    nearbyRoads: 1,
    lastUpdated: '13 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Balipara-Charduar-Tawang Road BCT'
  },
  {
    id: 'IND-NE-006',
    name: 'Kohima (Dzükou Valley Foot)',
    state: 'Nagaland',
    region: 'North-East',
    lat: 25.6701,
    lng: 94.1077,
    riskScore: 82,
    riskLevel: 'High',
    rainfall24h: 114,
    soilMoisture: 79,
    slope: 35,
    elevation: 1444,
    historicalIncidents: 10,
    nearbyRoads: 2,
    lastUpdated: '8 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Dimapur-Kohima Highway NH-29'
  },
  {
    id: 'IND-NE-007',
    name: 'Noney / Tupul (Railway Yard)',
    state: 'Manipur',
    region: 'North-East',
    lat: 24.7865,
    lng: 93.6378,
    riskScore: 95,
    riskLevel: 'Critical',
    rainfall24h: 190,
    soilMoisture: 95,
    slope: 45,
    elevation: 520,
    historicalIncidents: 22,
    nearbyRoads: 1,
    lastUpdated: '4 minutes ago',
    roadStatus: 'Blocked',
    criticalCorridor: 'Imphal-Jiribam Highway NH-37'
  },
  {
    id: 'IND-NE-008',
    name: 'Haflong (Dima Hasao Hill Rail)',
    state: 'Assam',
    region: 'North-East',
    lat: 25.1764,
    lng: 93.0238,
    riskScore: 84,
    riskLevel: 'High',
    rainfall24h: 132,
    soilMoisture: 81,
    slope: 33,
    elevation: 966,
    historicalIncidents: 14,
    nearbyRoads: 2,
    lastUpdated: '17 minutes ago',
    roadStatus: 'Restricted',
    criticalCorridor: 'Lumding-Badarpur Hill Section'
  },
  {
    id: 'IND-NE-009',
    name: 'Guwahati (Kamakhya & Kharghuli)',
    state: 'Assam',
    region: 'North-East',
    lat: 26.1445,
    lng: 91.7362,
    riskScore: 62,
    riskLevel: 'Moderate',
    rainfall24h: 52,
    soilMoisture: 62,
    slope: 18,
    elevation: 55,
    historicalIncidents: 6,
    nearbyRoads: 6,
    lastUpdated: '28 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Guwahati Urban Ring Road'
  },
  {
    id: 'IND-NE-010',
    name: 'Itanagar (Papum Pare Cut)',
    state: 'Arunachal Pradesh',
    region: 'North-East',
    lat: 27.0844,
    lng: 93.6053,
    riskScore: 71,
    riskLevel: 'Moderate',
    rainfall24h: 68,
    soilMoisture: 67,
    slope: 24,
    elevation: 440,
    historicalIncidents: 6,
    nearbyRoads: 3,
    lastUpdated: '35 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'NH-415 Trans-Arunachal Highway'
  },

  // ==========================================
  // EASTERN GHATS & CENTRAL
  // ==========================================
  {
    id: 'IND-EG-001',
    name: 'Koraput (Eastern Ghats Slopes)',
    state: 'Odisha',
    region: 'Eastern Ghats',
    lat: 18.8135,
    lng: 82.7118,
    riskScore: 68,
    riskLevel: 'Moderate',
    rainfall24h: 62,
    soilMoisture: 64,
    slope: 22,
    elevation: 870,
    historicalIncidents: 5,
    nearbyRoads: 3,
    lastUpdated: '40 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Rayagada-Koraput Ghat NH-26'
  },
  {
    id: 'IND-EG-002',
    name: 'Araku Valley (Ananthagiri Ghat)',
    state: 'Andhra Pradesh',
    region: 'Eastern Ghats',
    lat: 18.3273,
    lng: 82.8775,
    riskScore: 65,
    riskLevel: 'Moderate',
    rainfall24h: 58,
    soilMoisture: 60,
    slope: 20,
    elevation: 911,
    historicalIncidents: 4,
    nearbyRoads: 4,
    lastUpdated: '45 minutes ago',
    roadStatus: 'Open',
    criticalCorridor: 'Visakhapatnam-Araku Hill Road'
  }
];

export interface Alert {
  id: string;
  locationId: string;
  level: RiskLevel;
  region: RegionZone;
  reason: string;
  time: string;
  recommendedAction: string;
  isReviewed: boolean;
}

export const initialAlerts: Alert[] = [
  {
    id: 'ALT-001',
    locationId: 'IND-WG-001', // Wayanad
    level: 'Critical',
    region: 'Western Ghats',
    reason: 'Precipitation threshold >200mm breached + severe saturated regolith slope failure warning.',
    time: '4 minutes ago',
    recommendedAction: 'Immediate evacuation of Chooralmala-Mundakkai riverine slopes. Divert all ghat traffic.',
    isReviewed: false
  },
  {
    id: 'ALT-002',
    locationId: 'IND-WH-001', // Joshimath
    level: 'Critical',
    region: 'Western Himalayas',
    reason: 'Active ground subsidence combined with continuous monsoon downpour accelerating fissures.',
    time: '12 minutes ago',
    recommendedAction: 'Suspend heavy vehicle movement on NH-07. Initiate drone volumetric survey of active fissures.',
    isReviewed: false
  },
  {
    id: 'ALT-003',
    locationId: 'IND-WH-005', // Ramban
    level: 'Critical',
    region: 'Western Himalayas',
    reason: 'Shooting stones and massive mud debris avalanche blocking NH-44 at Panthyal.',
    time: '20 minutes ago',
    recommendedAction: 'Halt all vehicular convoys at Udhampur and Qazigund. Mobilize BRO earthmovers.',
    isReviewed: false
  },
  {
    id: 'ALT-004',
    locationId: 'IND-NE-001', // Gangtok/Mangan
    level: 'Critical',
    region: 'North-East',
    reason: 'Teesta basin torrential deluge triggering multi-point road slumping on NH-10.',
    time: '35 minutes ago',
    recommendedAction: 'Issue high-level advisory for Sikkim-Siliguri axis. Keep NDRF battalion on 15-min standby.',
    isReviewed: false
  },
  {
    id: 'ALT-005',
    locationId: 'IND-WG-003', // Irshalwadi / Raigad
    level: 'Critical',
    region: 'Western Ghats',
    reason: 'Intense Konkan cloudburst (178mm/24h) causing high pore-water pressure on steep Sahyadri spur.',
    time: '50 minutes ago',
    recommendedAction: 'Issue priority warning to tribal hamlets along the ridge. Establish relief camp at base camp.',
    isReviewed: true
  },
  {
    id: 'ALT-006',
    locationId: 'IND-WH-003', // Shimla
    level: 'High',
    region: 'Western Himalayas',
    reason: 'Saturated slope mantle beneath residential sectors with localized tree tilting.',
    time: '1 hour ago',
    recommendedAction: 'Inspect drainage channels and issue caution notice to multi-story structures on steep grade.',
    isReviewed: true
  }
];

export interface FieldReport {
  id: string;
  location: string;
  state: string;
  region: RegionZone;
  type: 'Landslide' | 'Road Blockage' | 'Slope Crack' | 'Slope Movement' | 'Flood' | 'Rockfall' | 'Other';
  severity: 'Low' | 'Medium' | 'High' | 'Critical';
  reportedBy: string;
  time: string;
  status: 'Pending' | 'Verified' | 'Resolved';
  coordinates?: string;
}

export const initialReports: FieldReport[] = [
  {
    id: 'RPT-001',
    location: 'Wayanad, Meppadi-Chooralmala Bridge Point',
    state: 'Kerala',
    region: 'Western Ghats',
    type: 'Landslide',
    severity: 'Critical',
    reportedBy: 'Disaster Management Officer',
    time: '11:15 AM',
    status: 'Verified',
    coordinates: '11.5543, 76.1340'
  },
  {
    id: 'RPT-002',
    location: 'Joshimath, Sunil Ward Crack Zone',
    state: 'Uttarakhand',
    region: 'Western Himalayas',
    type: 'Slope Crack',
    severity: 'Critical',
    reportedBy: 'GSI Field Geologist',
    time: '10:42 AM',
    status: 'Verified',
    coordinates: '30.5526, 79.5630'
  },
  {
    id: 'RPT-003',
    location: 'Ramban, NH-44 Panthyal Chute',
    state: 'Jammu & Kashmir',
    region: 'Western Himalayas',
    type: 'Rockfall',
    severity: 'High',
    reportedBy: 'Traffic Police Inspector',
    time: '09:30 AM',
    status: 'Verified',
    coordinates: '33.2427, 75.1951'
  },
  {
    id: 'RPT-004',
    location: 'Shillong, NH-06 Umiam Canyon',
    state: 'Meghalaya',
    region: 'North-East',
    type: 'Road Blockage',
    severity: 'High',
    reportedBy: 'Public Works Department',
    time: '08:50 AM',
    status: 'Verified',
    coordinates: '25.5788, 91.8933'
  },
  {
    id: 'RPT-005',
    location: 'Madikeri, Sampaje Ghat NH-275',
    state: 'Karnataka',
    region: 'Western Ghats',
    type: 'Slope Movement',
    severity: 'Medium',
    reportedBy: 'Citizen Volunteer',
    time: '07:20 AM',
    status: 'Pending',
    coordinates: '12.4244, 75.7382'
  }
];
