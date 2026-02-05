# MedoCare Project Structure

```
MedoCare/
├── backend/                          # Node.js Backend
│   ├── package.json                  # Backend dependencies
│   ├── server.js                     # Main server file with all APIs
│   ├── .env.example                  # Environment configuration template
│   └── .env                          # Environment variables (create from .env.example)
│
├── frontend/                         # Flutter Mobile App
│   ├── pubspec.yaml                  # Flutter dependencies
│   ├── lib/
│   │   ├── main.dart                 # App entry point
│   │   ├── models/
│   │   │   └── hospital.dart         # Hospital data model
│   │   ├── services/
│   │   │   ├── api_service.dart      # Backend API communication
│   │   │   └── ai_guidance_service.dart # AI first-aid instructions
│   │   ├── screens/
│   │   │   ├── emergency_selection_screen.dart # Emergency type selection
│   │   │   ├── hospital_list_screen.dart       # Hospital list with filters
│   │   │   ├── map_navigation_screen.dart      # OpenStreetMap navigation
│   │   │   ├── ai_guidance_screen.dart         # Step-by-step first aid
│   │   │   └── video_assistance_screen.dart    # WebRTC video assistance
│   │   └── widgets/                  # Reusable UI components
│
├── Web Interface/                    # HTML/CSS/JS Web Pages
│   ├── login.html                    # Main landing page
│   ├── hospital.html                 # Hospital finder
│   ├── dashboard.html                # Hospital dashboard
│   ├── admin.html                    # Admin registration
│   ├── service.html                  # Ambulance service
│   └── style.css                     # Shared styles
│
├── Documentation/
│   ├── README.md                     # Complete project documentation
│   ├── start-backend.bat             # Backend startup script
│   └── start-frontend.bat            # Frontend startup script
│
└── Assets/
    └── images/                       # App icons and images
```

## Key Components

### Backend APIs (server.js)
- `/hospitals/nearby` - Get hospitals near user location
- `/beds/live` - Real-time bed availability
- `/match-hospital-by-emergency` - Match hospital by emergency type
- `/eta` - Calculate estimated time of arrival
- `/precheckin` - Pre-register patient

### Flutter Screens
1. **Emergency Selection** - Choose emergency type (cardiac, breathing, trauma, etc.)
2. **Hospital List** - View nearby hospitals with filters and bed availability
3. **Map Navigation** - OpenStreetMap with route to selected hospital
4. **AI Guidance** - Step-by-step first aid instructions
5. **Video Assistance** - WebRTC video call with AI assistant

### Web Interface
- **Patient Interface** - Find hospitals and emergency services
- **Hospital Dashboard** - Manage hospital status and bed availability
- **Admin Panel** - Hospital registration and management

## Technology Stack

### Backend
- **Node.js + Express** - REST API server
- **Socket.IO** - Real-time updates
- **Firebase** - Database and authentication
- **CORS** - Cross-origin resource sharing

### Frontend (Mobile)
- **Flutter** - Cross-platform mobile framework
- **flutter_map** - OpenStreetMap integration
- **geolocator** - GPS location services
- **flutter_webrtc** - Video calling functionality
- **http** - API communication

### Frontend (Web)
- **HTML5** - Structure
- **CSS3** - Styling and responsive design
- **JavaScript** - Interactive functionality

## Features Implemented

✅ **Maps & Routing** - OpenStreetMap with manual ETA calculation
✅ **Real-Time Hospital System** - Live bed availability and status
✅ **AI Guidance Module** - Rule-based emergency instructions
✅ **Live Video UI** - WebRTC placeholder with working interface
✅ **Emergency Selection** - Multiple emergency types supported
✅ **Hospital Matching** - Algorithm to match best hospital for emergency
✅ **Pre-registration** - Patient pre-check-in during travel
✅ **Responsive Design** - Works on mobile and desktop

## ETA Calculation Details

**Formula**: `ETA = distance / assumed_speed`
- **assumed_speed**: 40 km/h (documented city average with traffic)
- **distance_method**: Haversine formula (great-circle distance)
- **units**: Distance in km, ETA in minutes

## Getting Started

1. **Start Backend**: Run `start-backend.bat` or `cd backend && npm start`
2. **Start Frontend**: Run `start-frontend.bat` or `cd frontend && flutter run`
3. **Open Web**: Open `login.html` in browser for web interface

## Emergency Types Supported

- Heart Attack / Cardiac
- Breathing Problems  
- Accident / Trauma
- Fracture / Broken Bone
- Unconscious Person
- Severe Bleeding
- Burns
- General Emergency

Each emergency type has specific AI guidance and hospital matching algorithms.