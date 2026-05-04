# 🚑 CuroPilot Healthcare Mobile

CuroPilot Healthcare Mobile is the field-side counterpart to the hospital web dashboard. It empowers paramedics and ambulance drivers to initiate emergency cases, conduct rapid patient assessments, and coordinate with hospitals in real-time. The app bridges the critical gap during the "Golden Hour" with AI-driven triage and instant hospital coordination.

---

## � Comprehensive Feature Set

### 1. **AI-Powered Patient Intake & Triage** (The "Assessment" Module)
- **Rapid Triage Form**: Multi-step patient intake with smart field population
- **Google Gemini AI Integration**: Auto-suggests symptoms, severity, and recommendations based on patient interview
- **Flexible Data Entry**: Critical fields prioritized; non-critical fields can be skipped during rapid transit (shows "Unknown" if skipped)
- **Multi-Language Support**: Forms adapt to regional languages for accessibility
- **Real-time Validation**: Instant feedback on critical medical data

### 2. **Emergency Case Management** (The "Cases" Module)
- **One-Click Case Creation**: Instantly create and dispatch emergency with one tap
- **Live Case Tracking**: Real-time status updates as case progresses (Created → Accepted → En Route → Arrived)
- **Case History**: Complete log of all emergencies with quick-access filtering
- **Assigned Hospital Details**: View accepting hospital info, bed availability, and ETA calculations
- **Case Notes & Comments**: Collaborative notes between paramedics and hospital staff

### 3. **Live Ambulance Tracking** (The "Location" Module)
- **GPS Real-time Tracking**: Continuous location broadcast to hospital dashboard
- **Route Navigation**: Integration with Google Maps for optimal path to hospital
- **ETA Calculation**: Automatic estimated arrival time with traffic consideration
- **Location History**: Track ambulance movement patterns for analytics

### 4. **Medical Documentation & Capture**
- **Barcode Scanning**: Quick patient ID lookup from medical records
- **Photo Capture**: Document patient condition, injuries, or medical devices
- **Audio/Video Recording**: Capture paramedic observations for clinical handover
- **PDF Export**: Generate printable case reports for hospital records
- **Document OCR**: Text recognition from medical documents for quick data entry

### 5. **Communication & Notifications** (Real-Time)
- **Role-Based Alerts**: Receive notifications based on paramedic/driver role
- **Notification Center**: In-app notification history with action buttons
- **Two-Way Messaging**: Direct communication with assigned hospital staff
- **Case Updates**: Push notifications for case acceptance, hospital readiness, etc.
- **Emergency Escalation**: Priority alerts for critical cases

### 6. **Advanced ML Features**
- **Barcode & QR Scanning**: Patient identification and medical record lookup
- **Face Detection**: Optional patient verification (with consent)
- **Text Recognition (OCR)**: Extract data from prescriptions, medical ID cards
- **Speech-to-Text**: Hands-free data entry while attending to patient
- **Language Translation**: Real-time symptom description translation

### 7. **Real-Time Hospital Coordination**
- **Accept/Reject Notifications**: Instant feedback when hospital accepts case
- **Resource Availability**: View real-time bed status, equipment availability
- **Agora Video Call**: Live video consultation with hospital doctor (if available)
- **Streaming Case Updates**: Hospital dashboard updates as paramedic updates case

---

## 📱 User Workflows

### For Paramedics (Primary Users)

**Workflow 1: Rapid Emergency Creation**
```
Emergency Call Received
    ↓
Tap "New Case" → Emergency Card Created
    ↓
AI Auto-Populates Critical Fields
    ↓
Paramedic Confirms/Corrects Data
    ↓
Tap "Dispatch" → Case Sent to Hospitals
    ↓
Receive Hospital Accept/Reject
    ↓
Navigate to Accepted Hospital
    ↓
Tap "Arrived" → Case Completion
```

**Workflow 2: Patient Assessment**
```
Patient Interview Started
    ↓
Use AI Triage Assistant
    ↓
Chatbot Suggests Next Questions
    ↓
Form Auto-Fills with Responses
    ↓
Severity & Risk Flags Generated
    ↓
Hospital Receives Updated Case
```

### For Ambulance Drivers

**Workflow: Navigation & Tracking**
```
Case Assigned
    ↓
View Route to Hospital
    ↓
Real-Time GPS Tracking (to hospital)
    ↓
Monitor Case Status & Notifications
    ↓
Arrive at Hospital
    ↓
Mark Case as "Arrived"
```


---

## 🛠️ Technology Stack

### Mobile Framework & State Management
| Component | Technology | Version |
|-----------|-----------|---------|
| **Framework** | Flutter | ^3.7.2 |
| **Language** | Dart | ^3.7.2 |
| **State Management** | GetX | ^4.7.3 |
| **Local Storage** | GetStorage & SQLite | ^2.1.1 & ^2.4.2 |

### Backend & Real-Time Services
| Service | Purpose | Version |
|---------|---------|---------|
| **Firebase Auth** | User authentication & OTP | ^6.2.0 |
| **Cloud Firestore** | Real-time case data sync | ^6.1.3 |
| **Firebase Storage** | Store case photos & documents | ^13.2.0 |
| **Firebase Messaging** | Push notifications | ^16.1.3 |

### AI & ML Services
| Service | Purpose | Version |
|---------|---------|---------|
| **Google Gemini** | Patient triage AI & suggestions | Latest |
| **Google ML Kit** | Barcode scanning, OCR, face detection | ^0.20.0 |
| **Speech-to-Text** | Hands-free voice input | ^7.3.0 |
| **Google Translate** | Multi-language support | Latest |

### Real-Time Communication
| Service | Purpose | Version |
|---------|---------|---------|
| **Agora RTC** | Video calls with hospital doctor | ^6.5.3 |
| **Firestore Realtime** | Live case updates & GPS tracking | ^6.1.3 |

### Utilities
| Package | Purpose | Version |
|---------|---------|---------|
| **Geolocator** | GPS location tracking | ^14.0.2 |
| **Flutter Map** | Map display & navigation | ^8.2.2 |
| **Image Picker** | Capture photos of patient | ^1.2.1 |
| **PDF** | Generate case reports | ^3.11.3 |
| **Permission Handler** | Request device permissions | ^12.0.1 |



---

## 📂 Project Structure

```
curopilot_healthcare/
├── lib/
│   ├── main.dart                      # App entry point
│   ├── Controller/                    # State management
│   │   ├── auth_controller.dart       # Login/registration
│   │   ├── emergency_controller.dart  # Case management
│   │   ├── ai_assistant_controller.dart # Triage AI
│   │   ├── live_case_controller.dart  # Real-time tracking
│   │   ├── profile_controller.dart    # User profile
│   │   └── notification_controller.dart
│   │
│   ├── Services/
│   │   ├── ai_service.dart            # Gemini AI calls
│   │   ├── ai_intake_service.dart     # Triage logic
│   │   ├── database_service.dart      # Firestore ops
│   │   └── connectivity_service.dart  # Network handling
│   │
│   ├── View/                          # UI Screens
│   │   ├── login_page_view.dart
│   │   ├── register_page_view.dart
│   │   ├── home_page_view.dart
│   │   ├── patient_details_view.dart  # Triage form
│   │   ├── live_active_case_view.dart # Tracking
│   │   ├── cases_view.dart
│   │   ├── aichatbot_assistant_view.dart
│   │   └── notifications_view.dart
│   │
│   ├── Model/                         # Data models
│   ├── widgets/                       # Reusable components
│   ├── utils/                         # Helper functions
│   └── Localization/                  # Multi-language
│
├── assets/
│   ├── images/                        # App icons
│   ├── videos/                        # Demo content
│   └── lotties/                       # Animations
│
├── android/                           # Android config
├── ios/                               # iOS config
├── pubspec.yaml                       # Dependencies
└── .env                               # Environment vars
```



---

## 🎯 Fully Guided Operating Instructions

### 1. Access the Mobile App

To test the app immediately, use the following pre-configured paramedic credentials:

```
📧 Email: om12@gmail.com
🔐 Password: om@12345678
```

**User Role**: Paramedic  
**Hospital**: Test Hospital Network  
**Features Available**: Full access to emergency case creation and tracking

---

### 2. Initial Setup (First-Time Launch)

**Step 1**: Open the app and log in with provided credentials

**Step 2**: Profile Setup Modal
- Enter your **Full Name**
- Select your **Role** (Paramedic / Driver / Admin)
- Enter **Contact Number**
- Set **Shift Timing** (optional)
- Tap **Save** → Profile stored permanently in system

**Step 3**: Home Dashboard Appears
- View available hospitals nearby
- Access all modules from bottom navigation

---

### 3. Creating Your First Emergency Case

**Step 1: Tap "New Case" Button**
```
Home → "New Emergency" or Floating Action Button
```

**Step 2: Quick Patient Info**
- Patient Name (auto-suggests "Unknown" if paramedic skips)
- Age & Gender
- Chief Complaint / Symptoms

**Step 3: AI Triage Assistance**
- Tap "Ask AI" or "Chat with Assistant"
- Describe patient condition in your own words
- AI suggests next questions and medical codes
- Form auto-populates as you confirm suggestions

**Step 4: Critical Flags**
- App highlights critical conditions (chest pain, unconsciousness, etc.)
- Automatic escalation flag for severe cases

**Step 5: Hospital Selection**
- App shows nearby hospitals with:
  - Available beds
  - Response time
  - Specialty departments
- Tap **"Dispatch Case"** → Case sent to all nearby hospitals

**Step 6: Await Hospital Response**
- Receive notification when hospital **Accepts** or **Rejects**
- If accepted, navigate to hospital with GPS
- Real-time ambulance tracking active

---

### 4. Live Case Tracking

**During Transport:**
```
Live Active Case Screen
├── Map View → Shows your ambulance & hospital location
├── ETA Countdown → Updates as you drive
├── Case Status Timeline → Created → Accepted → En Route → Arrived
├── Hospital Details → Bed assigned, receiving doctor, equipment ready
└── Messaging → Chat with hospital staff if needed
```

**Upon Hospital Arrival:**
- Tap **"Mark Arrived"** to complete case
- Submit final patient notes if needed
- Generate PDF report for hospital records

---

### 5. Notifications & Alerts

**Notification Types:**
```
🔴 CRITICAL CASE: Hospital needs immediate response
🟡 CASE ACCEPTED: Your emergency has been accepted
🟢 CASE UPDATE: Patient status updated by hospital
💬 MESSAGE: Hospital staff sent you a message
🎤 VIDEO CALL: Doctor requesting video consultation
```

**Action**: Tap notification → Open relevant screen

---

### 6. Using the AI Triage Assistant

**Access:**
```
Home → "AI Assistant" or Patient Details Screen → "Ask AI Button"
```

**Features:**
- Type or voice-record symptoms
- AI asks clarifying questions
- Auto-suggest medical severity codes
- Generate medical recommendations
- Real-time multi-language support

**Example:**
```
You: "Patient complaining of chest pain, shortness of breath"
AI: "How long has this been occurring? Any history of cardiac disease?"
You: "Started 10 mins ago, no history"
AI: "CRITICAL ALERT: Possible ACS/Heart Attack. Recommend immediate hospitalization."
```

---

## 📋 Installation & Deployment

### Local Development Setup

```bash
# 1. Clone repository
git clone <repo-url>
cd curopilot_healthcare

# 2. Install dependencies
flutter clean
flutter pub get

# 3. Setup .env file
# Create .env with:
# GEMINI_API_KEY=your_key
# FIREBASE_PROJECT_ID=your_project

# 4. Run on device/emulator
flutter run

# 5. For release build (Android)
flutter build apk --release

# 6. For release build (iOS)
flutter build ios --release
```

### Required Versions

```
Flutter: ^3.7.2
Dart: ^3.7.2
Java: 17
Gradle: 8.5
Android NDK: 27.0.12077973
```

---

## 🔥 Firebase Integration

### Firestore Collections Used

```
Firestore Database Structure:
├── users/
│   ├── paramedic profiles
│   ├── role & permissions
│   └── notifications (subcollection)
│
├── emergencies/
│   ├── case details
│   ├── patient info
│   ├── assigned hospital
│   └── real-time status
│
├── hospitals/
│   ├── facility info
│   ├── available beds
│   └── resource status
│
└── ambulances/
    ├── GPS location (real-time)
    ├── current status
    └── case assignment
```

### Real-Time Sync

✅ Case creation instantly reaches hospital  
✅ Hospital acceptance triggers notification  
✅ GPS location updates every 5 seconds  
✅ Case status changes sync in real-time  
✅ Notifications delivered via Firebase Cloud Messaging

---

## 🔒 Security & Privacy

✅ **End-to-End Encryption**: Sensitive patient data encrypted  
✅ **Secure Authentication**: OTP + Firebase Auth  
✅ **Role-Based Access**: Paramedics only see their own cases  
✅ **HIPAA Compliant**: Patient data handling follows healthcare standards  
✅ **No Hardcoded Credentials**: All API keys in .env file  
✅ **Session Timeout**: Auto-logout after inactivity  

---

## 🧪 Testing the App

### Test Scenarios

**Scenario 1: Create & Track Emergency**
1. Login with provided credentials
2. Tap "New Emergency"
3. Fill patient details (use AI assist)
4. Select hospital and dispatch
5. Observe real-time tracking
6. Mark arrived when done

**Scenario 2: AI Triage**
1. Tap "AI Assistant"
2. Describe patient condition
3. Let AI populate form
4. Review suggestions
5. Submit case

**Scenario 3: Multi-User Coordination**
1. Create case from paramedic app
2. Observe hospital dashboard (web) updates in real-time
3. Hospital accepts case
4. Receive notification on paramedic app
5. Track ambulance arrival on web dashboard

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| App won't start | Run `flutter clean && flutter pub get` |
| Firebase not connecting | Check .env file and internet connection |
| GPS not updating | Enable location permission in app settings |
| AI suggestions not appearing | Check Gemini API key in .env |
| Notifications not working | Ensure Firebase Cloud Messaging is enabled |

---

## 📊 Data Structure Conventions

**User Document Format:**
```
/users/{userId}
├── name: "Paramedic Name"
├── role: "paramedic" | "driver" | "admin"
├── hospital: "hospital-id"
├── contactNumber: "+91XXXXXXXXXX"
├── status: "active" | "offline"
└── createdAt: timestamp
```

**Emergency Case Format:**
```
/emergencies/{caseId}
├── patientName: "Patient Name" | "Unknown"
├── patientAge: 35
├── symptoms: ["chest pain", "shortness of breath"]
├── severity: "CRITICAL" | "HIGH" | "MEDIUM" | "LOW"
├── assignedHospital: "hospital-id"
├── ambulanceId: "ambulance-123"
├── status: "created" | "accepted" | "en_route" | "arrived"
├── location: {latitude, longitude}
├── createdAt: timestamp
└── caseNotes: ["note1", "note2"]
```

---

## 🎯 Quick Start Checklist

- [ ] Download and install app from build folder
- [ ] Create `.env` file with API keys
- [ ] Run `flutter pub get`
- [ ] Connect device/emulator
- [ ] Run `flutter run`
- [ ] Login with: **om12@gmail.com / om@12345678**
- [ ] Complete profile setup
- [ ] Create your first emergency case
- [ ] Track ambulance in real-time
- [ ] Test AI triage assistant

---

## 📞 Support & Contact

**For Issues or Questions:**
- 📧 Email: om12@gmail.com
- 📱 Test with provided credentials above
- 📖 See project documentation files for deep dives

---

## 🎊 Competition Ready

**Status**: ✅ **Production Ready**  
**Last Updated**: April 26, 2026  
**Version**: 1.0.0

Created for the CuroPilot Evaluation. **Saving lives through smarter coordination.**

├── emergencies/
│   ├── Case details
│   ├── Patient information
│   ├── Medical history
│   ├── Assigned ambulance
│   ├── Real-time status
│   └── Created timestamp

├── ambulances/
│   ├── Fleet information
│   ├── Current location (GPS)
│   ├── Availability status
│   ├── Driver assignment
│   └── Maintenance schedule

├── devices/
│   ├── Device/Tablet binding
│   ├── User assignment
│   ├── Hardware info
│   └── Last sync timestamp

└── approvalQueue/
    ├── Pending user registrations
    ├── Hospital assignment
    ├── Approval status
    └── Admin notes
```

### Real-Time Features

- **Live Case Updates**: Multi-user synchronized case modifications
- **GPS Tracking**: Real-time ambulance location updates
- **Notifications**: Instant push alerts for emergencies
- **Presence Status**: User online/offline tracking
- **Case Messaging**: Real-time communication between responders

### Security Rules

- Role-based access control (RBAC) enforced at database level
- User data isolation - paramedics see only their cases
- Hospital admins see all hospital data
- Field-level encryption for sensitive data
- Audit logging for compliance

---

## 📊 Advanced Features Deep Dive

### AI-Powered Triage System

The app uses **Google Gemini AI** for intelligent patient intake:

```
Patient Interview
    ↓
Form Population (AI)
    ↓
Symptom Analysis
    ↓
Severity Scoring
    ↓
Recommendations
    ↓
Emergency Escalation (if needed)
```

**Capabilities**:

- Natural language processing of symptoms
- Medical knowledge reasoning
- Real-time suggestions
- Risk assessment
- Treatment recommendations

### ML Kit Integrations

1. **Barcode Scanning**: Patient ID identification
2. **Face Detection**: Patient verification
3. **Text Recognition (OCR)**: Medical document digitization
4. **Digital Ink Recognition**: Handwritten note conversion
5. **Entity Extraction**: Medical term identification
6. **Translation**: Multi-language support
7. **Language Identification**: Automatic language detection

### Real-Time Communication

- **Agora RTC**: Video consultations between paramedics and doctors
- **WebRTC**: Peer-to-peer real-time data sync
- **Firestore Listeners**: Real-time case status updates
- **Firebase Messaging**: Push notifications
