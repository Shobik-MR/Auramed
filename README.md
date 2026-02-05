# MedoCare - Emergency Healthcare Application

A full-stack emergency healthcare web/mobile application that routes patients to the fastest available hospital, shows live bed availability, provides AI-based first-aid guidance, and includes live video assistance during travel.

## 🚀 Features

### Core Features
- **Real-time Hospital Routing**: Find the fastest route to available hospitals
- **Live Bed Availability**: Real-time hospital bed status and capacity
- **AI First-Aid Guidance**: Step-by-step emergency instructions
- **Live Video Assistance**: WebRTC-based video consultation with AI assistant
- **Emergency Pre-registration**: Pre-check-in to hospitals during travel
- **Maps & Navigation**: OpenStreetMap integration with route planning

### Emergency Types Supported
- Heart Attack / Cardiac emergencies
- Breathing problems
- Accident / Trauma
- Fractures / Broken bones
- Unconscious patients
- Severe bleeding
- Burns
- General emergencies

## 🏗️ Architecture

### Backend (Node.js + Express + Firebase)
- **REST APIs** for hospital data, bed availability, routing
- **Real-time updates** using Socket.IO
- **Firebase integration** for data storage
- **ETA calculations** with documented methodology

### Frontend (Flutter)
- **Cross-platform** mobile application
- **OpenStreetMap** integration (no Google Maps dependency)
- **WebRTC** for video assistance
- **Real-time UI updates**

### Web Interface
- **Hospital dashboard** for status management
- **Admin panel** for hospital registration
- **Patient interface** for emergency services

## 📋 Technical Requirements

### Backend Dependencies
- Node.js 16+
- Express.js
- Firebase Admin SDK
- Socket.IO
- CORS support

### Frontend Dependencies
- Flutter 3.0+
- flutter_map (OpenStreetMap)
- geolocator
- http client
- socket_io_client
- flutter_webrtc
- permission_handler

## 🚀 Quick Start

### 1. Backend Setup
```bash
cd backend
npm install
npm start
```

The backend will run on `http://localhost:3000`

### 2. Frontend Setup
```bash
cd frontend
flutter pub get
flutter run
```

### 3. Web Interface
Open `login.html` in your browser to access the web interface.

## 📡 API Documentation

### Base URL: `http://localhost:3000`

#### Get Nearby Hospitals
```
GET /hospitals/nearby?lat=40.7128&lng=-74.0060&radius=50
```

#### Get Live Bed Availability
```
GET /beds/live
```

#### Match Hospital by Emergency
```
POST /match-hospital-by-emergency
{
  "lat": 40.7128,
  "lng": -74.0060,
  "emergencyType": "cardiac",
  "severity": "critical"
}
```

#### Get ETA Calculation
```
GET /eta?hospitalId=1&lat=40.7128&lng=-74.0060
```

#### Pre-check-in Patient
```
POST /precheckin
{
  "hospitalId": 1,
  "patientInfo": {...},
  "emergencyType": "cardiac",
  "eta": 15
}
```

## 🧮 ETA Calculation Methodology

### Formula
```
ETA = distance / assumed_speed
```

### Parameters
- **assumed_speed**: 40 km/h (average city speed with traffic)
- **distance_method**: Haversine formula for great-circle distance
- **distance_units**: kilometers
- **eta_units**: minutes

### Distance Calculation
Uses the Haversine formula to calculate the great-circle distance between two points on Earth:

```javascript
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
```

## 🎯 AI Guidance System

### Rule-based Emergency Instructions
The AI guidance system provides step-by-step first aid instructions for:

- **Breathing Issues**: CPR and rescue breathing protocols
- **Cardiac Events**: Chest compressions and emergency response
- **Fractures**: Immobilization and stabilization techniques
- **Unconscious Patients**: Recovery position and monitoring
- **Bleeding**: Direct pressure and wound management
- **Burns**: Cooling and treatment protocols

### Features
- Step-by-step visual guidance
- Progress tracking
- Emergency-specific tips
- Completion verification

## 📹 Video Assistance

### WebRTC Implementation
- **Local video stream**: User's camera feed
- **Remote video stream**: AI assistant (placeholder)
- **Audio/Video controls**: Mute, camera toggle
- **Connection status**: Live connection indicators
- **Emergency context**: Shares emergency type with assistant

### Features
- Real-time video communication
- Camera and microphone controls
- Connection status monitoring
- Emergency-specific assistance

## 🗺️ Maps & Navigation

### OpenStreetMap Integration
- **No Google Maps dependency** in core version
- **flutter_map** package for Flutter integration
- **Real-time location** tracking
- **Route visualization** with polylines
- **Hospital markers** with status indicators

### Features
- User location marker
- Hospital location markers
- Route polyline visualization
- Real-time navigation updates
- Distance and ETA display

## 🏥 Hospital Management

### Real-time Status Updates
- Bed availability tracking
- Specialist availability
- Emergency capacity monitoring
- Pre-registration management

### Dashboard Features
- Hospital status management
- Bed count updates
- Doctor availability
- Emergency alerts

## 🔧 Development Setup

### Environment Variables
Create a `.env` file in the backend directory:
```
PORT=3000
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email
```

### Firebase Setup
1. Create a Firebase project
2. Enable Firestore/Realtime Database
3. Download service account key
4. Configure Firebase Admin SDK

### Flutter Configuration
1. Ensure Flutter SDK is installed
2. Configure Android/iOS development environment
3. Add required permissions for location and camera access

## 📱 Mobile App Screens

1. **Emergency Selection Screen**: Choose emergency type
2. **Hospital List Screen**: View nearby hospitals with filters
3. **Map Navigation Screen**: Real-time navigation to hospital
4. **AI Guidance Screen**: Step-by-step first aid instructions
5. **Video Assistance Screen**: Live video consultation

## 🌐 Web Interface

1. **Main Landing Page** (`login.html`): Entry point with emergency services
2. **Hospital Finder** (`hospital.html`): Search and filter hospitals
3. **Hospital Dashboard** (`dashboard.html`): Manage hospital status
4. **Admin Panel** (`admin.html`): Hospital registration
5. **Ambulance Service** (`service.html`): Ambulance coordination

## 🔒 Security Considerations

- Input validation on all API endpoints
- CORS configuration for web security
- Permission handling for location and camera access
- Secure WebRTC implementation
- Data privacy compliance

## 🚀 Deployment

### Backend Deployment
- Deploy to cloud platforms (AWS, Google Cloud, Heroku)
- Configure environment variables
- Set up Firebase production environment
- Enable HTTPS for secure communication

### Frontend Deployment
- Build Flutter app for Android/iOS
- Configure app store deployment
- Set up production API endpoints
- Test on multiple devices

## 📊 Monitoring & Analytics

- Real-time hospital status monitoring
- Emergency response time tracking
- User location analytics (anonymized)
- System performance metrics

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Emergency Contacts

For immediate medical emergencies, always call your local emergency services:
- US: 911
- India: 108
- UK: 999
- EU: 112

## 📞 Support

For technical support or questions about MedoCare:
- Email: support@medocare.com
- Documentation: [docs.medocare.com]
- Issues: [GitHub Issues]

---

**MedoCare** - Connecting patients to care when every second counts. 🏥❤️