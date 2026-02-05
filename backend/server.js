const express = require('express');
const cors = require('cors');
const http = require('http');
const socketIo = require('socket.io');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

app.use(cors());
app.use(express.json());

// Mock hospital data (replace with Firebase in production)
let hospitals = [
  {
    id: 1,
    name: "MedoCare General Hospital",
    lat: 40.7128,
    lng: -74.0060,
    address: "123 Health St, New York, NY",
    phone: "+1-555-0101",
    emergencyBeds: 15,
    availableBeds: 8,
    specialists: ["Cardiology", "Emergency", "Trauma"],
    status: "available"
  },
  {
    id: 2,
    name: "City Emergency Center",
    lat: 40.7589,
    lng: -73.9851,
    address: "456 Care Ave, New York, NY",
    phone: "+1-555-0102",
    emergencyBeds: 20,
    availableBeds: 3,
    specialists: ["Emergency", "Pediatrics", "Surgery"],
    status: "busy"
  },
  {
    id: 3,
    name: "Metro Health Hub",
    lat: 40.6892,
    lng: -74.0445,
    address: "789 Medical Blvd, New York, NY",
    phone: "+1-555-0103",
    emergencyBeds: 12,
    availableBeds: 0,
    specialists: ["Emergency", "Orthopedics"],
    status: "full"
  }
];

// Calculate distance between two points (Haversine formula)
function calculateDistance(lat1, lng1, lat2, lng2) {
  const R = 6371; // Earth's radius in km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLng = (lng2 - lng1) * Math.PI / 180;
  const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
    Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
    Math.sin(dLng/2) * Math.sin(dLng/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  return R * c;
}

// Calculate ETA (distance / assumed_speed)
// assumed_speed: 40 km/h (average city speed with traffic)
// distance: calculated using Haversine formula in km
// units: ETA returned in minutes
function calculateETA(distance) {
  const assumedSpeed = 40; // km/h
  const etaHours = distance / assumedSpeed;
  return Math.round(etaHours * 60); // Convert to minutes
}

// API Routes

// Get nearby hospitals
app.get('/hospitals/nearby', (req, res) => {
  const { lat, lng, radius = 50 } = req.query;
  
  if (!lat || !lng) {
    return res.status(400).json({ error: 'Latitude and longitude required' });
  }

  const userLat = parseFloat(lat);
  const userLng = parseFloat(lng);
  
  const nearbyHospitals = hospitals.map(hospital => {
    const distance = calculateDistance(userLat, userLng, hospital.lat, hospital.lng);
    const eta = calculateETA(distance);
    
    return {
      ...hospital,
      distance: Math.round(distance * 100) / 100, // Round to 2 decimal places
      eta: eta
    };
  }).filter(hospital => hospital.distance <= radius)
    .sort((a, b) => a.distance - b.distance);

  res.json({
    success: true,
    hospitals: nearbyHospitals,
    calculation_info: {
      assumed_speed: "40 km/h",
      distance_method: "Haversine formula",
      distance_units: "kilometers",
      eta_units: "minutes"
    }
  });
});

// Get live bed availability
app.get('/beds/live', (req, res) => {
  const bedData = hospitals.map(hospital => ({
    hospitalId: hospital.id,
    name: hospital.name,
    totalBeds: hospital.emergencyBeds,
    availableBeds: hospital.availableBeds,
    occupancyRate: Math.round(((hospital.emergencyBeds - hospital.availableBeds) / hospital.emergencyBeds) * 100),
    status: hospital.status,
    lastUpdated: new Date().toISOString()
  }));

  res.json({
    success: true,
    beds: bedData
  });
});

// Match hospital by emergency type
app.post('/match-hospital-by-emergency', (req, res) => {
  const { lat, lng, emergencyType, severity } = req.body;
  
  if (!lat || !lng || !emergencyType) {
    return res.status(400).json({ error: 'Location and emergency type required' });
  }

  const userLat = parseFloat(lat);
  const userLng = parseFloat(lng);
  
  let filteredHospitals = hospitals.filter(hospital => {
    // Filter by availability and specialist match
    if (hospital.availableBeds === 0) return false;
    
    switch(emergencyType.toLowerCase()) {
      case 'cardiac':
        return hospital.specialists.includes('Cardiology');
      case 'trauma':
        return hospital.specialists.includes('Trauma');
      case 'pediatric':
        return hospital.specialists.includes('Pediatrics');
      default:
        return hospital.specialists.includes('Emergency');
    }
  });

  const matchedHospitals = filteredHospitals.map(hospital => {
    const distance = calculateDistance(userLat, userLng, hospital.lat, hospital.lng);
    const eta = calculateETA(distance);
    
    return {
      ...hospital,
      distance: Math.round(distance * 100) / 100,
      eta: eta,
      matchScore: severity === 'critical' ? 
        (hospital.availableBeds * 0.7 + (50 - distance) * 0.3) :
        (hospital.availableBeds * 0.5 + (50 - distance) * 0.5)
    };
  }).sort((a, b) => b.matchScore - a.matchScore);

  res.json({
    success: true,
    recommendedHospital: matchedHospitals[0] || null,
    alternatives: matchedHospitals.slice(1, 3),
    emergencyType,
    severity
  });
});

// Get ETA for specific hospital
app.get('/eta', (req, res) => {
  const { hospitalId, lat, lng } = req.query;
  
  const hospital = hospitals.find(h => h.id == hospitalId);
  if (!hospital) {
    return res.status(404).json({ error: 'Hospital not found' });
  }

  const distance = calculateDistance(parseFloat(lat), parseFloat(lng), hospital.lat, hospital.lng);
  const eta = calculateETA(distance);

  res.json({
    success: true,
    hospitalId: hospital.id,
    hospitalName: hospital.name,
    distance: Math.round(distance * 100) / 100,
    eta: eta,
    calculation_details: {
      assumed_speed: "40 km/h",
      distance_method: "Haversine formula",
      formula: "ETA = distance / assumed_speed"
    }
  });
});

// Pre-check-in patient
app.post('/precheckin', (req, res) => {
  const { hospitalId, patientInfo, emergencyType, eta } = req.body;
  
  const hospital = hospitals.find(h => h.id == hospitalId);
  if (!hospital) {
    return res.status(404).json({ error: 'Hospital not found' });
  }

  const preCheckinId = Date.now().toString();
  
  // Simulate pre-registration
  const preCheckin = {
    id: preCheckinId,
    hospitalId,
    hospitalName: hospital.name,
    patientInfo,
    emergencyType,
    estimatedArrival: new Date(Date.now() + eta * 60000).toISOString(),
    status: 'pre-registered',
    createdAt: new Date().toISOString()
  };

  // Emit real-time update
  io.emit('preCheckinUpdate', preCheckin);

  res.json({
    success: true,
    preCheckinId,
    message: 'Pre-registration successful',
    estimatedArrival: preCheckin.estimatedArrival,
    hospitalContact: hospital.phone
  });
});

// Socket.IO for real-time updates
io.on('connection', (socket) => {
  console.log('Client connected:', socket.id);
  
  socket.on('requestBedUpdates', () => {
    socket.emit('bedUpdate', hospitals);
  });
  
  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
  });
});

// Simulate real-time bed updates
setInterval(() => {
  hospitals.forEach(hospital => {
    // Random bed availability changes
    if (Math.random() > 0.8) {
      const change = Math.floor(Math.random() * 3) - 1;
      hospital.availableBeds = Math.max(0, Math.min(hospital.emergencyBeds, hospital.availableBeds + change));
      
      if (hospital.availableBeds === 0) hospital.status = 'full';
      else if (hospital.availableBeds <= 3) hospital.status = 'busy';
      else hospital.status = 'available';
    }
  });
  
  io.emit('bedUpdate', hospitals);
}, 30000); // Update every 30 seconds

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`MedoCare Backend running on port ${PORT}`);
  console.log('API Documentation:');
  console.log('- GET /hospitals/nearby?lat=40.7128&lng=-74.0060');
  console.log('- GET /beds/live');
  console.log('- POST /match-hospital-by-emergency');
  console.log('- GET /eta?hospitalId=1&lat=40.7128&lng=-74.0060');
  console.log('- POST /precheckin');
});