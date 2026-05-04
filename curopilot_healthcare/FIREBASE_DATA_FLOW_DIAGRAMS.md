# 🎯 FIREBASE ARCHITECTURE & DATA FLOW DIAGRAMS

---

## 1. COMPLETE USER APPROVAL WORKFLOW

```
┌─────────────────────────────────────────────────────────────────┐
│                     PARAMEDIC REGISTRATION                      │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────┐
│ Mobile App: User fills registration form             │
│  - Name, Email, Phone, License                       │
│  - Role: "paramedic" or "driver"                    │
│  - Select Hospital                                   │
└──────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────┐
│ Firebase Auth: Create user with email+password       │
│  → Returns: uid (e.g., "abc123xyz789")              │
└──────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────┐
│ Create users/{uid} document:                         │
│ {                                                    │
│   "uid": "abc123xyz789",                            │
│   "name": "John Paramedic",                         │
│   "email": "john@paramedic.com",                    │
│   "role": "paramedic",                              │
│   "status": "pending",  ← KEY!                      │
│   "hospitalId": "hosp_001",                         │
│   "createdAt": Timestamp                            │
│ }                                                    │
└──────────────────────────────────────────────────────┘
                              ↓
        ┌─────────────────────┴─────────────────────┐
        │                                           │
    "pending"                              Trigger Cloud Function:
        ↓                                  approvalQueue entry created
┌──────────────────────────────────────────────────────┐
│ approvalQueue/approval_abc123_1629843200             │
│ {                                                    │
│   "uid": "abc123xyz789",                           │
│   "userName": "John Paramedic",                    │
│   "email": "john@paramedic.com",                   │
│   "role": "paramedic",                             │
│   "status": "pending",                             │
│   "hospitalId": "hosp_001",                        │
│   "createdAt": Timestamp                           │
│ }                                                   │
└──────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│              WEB DASHBOARD: HOSPITAL ADMIN                      │
│  Admin logs in → Sees "Pending Approvals" list                 │
│  Query: approvalQueue[hospitalId==hosp_001 & status==pending]  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                    Admin clicks "APPROVE"
                              ↓
        ┌─────────────────────┴─────────────────────┐
        │                                           │
    Update users/abc123xyz789:                  Trigger Cloud Function:
    - status: "active"  ← KEY!                  Create notification
    - approvedBy: admin_uid                     Send email
    - updatedAt: Timestamp
        │
        └───────────────────┬───────────────────┘
                            ↓
┌──────────────────────────────────────────────────────┐
│ Create users/abc123xyz789/notifications/{notifId}:   │
│ {                                                    │
│   "title": "Registration Approved",                │
│   "message": "You've been approved! Login now.",   │
│   "type": "approval",                              │
│   "isRead": false,                                 │
│   "createdAt": Timestamp                           │
│ }                                                   │
└──────────────────────────────────────────────────────┘
                              ↓
    ┌─────────────────────────────────────────────────┐
    │ Mobile App: PendingApprovalView                  │
    │  - Polls every 5 seconds: users/abc123/status   │
    │  - Detects status change: "pending" → "active"  │
    └─────────────────────────────────────────────────┘
                              ↓
    ┌─────────────────────────────────────────────────┐
    │ ✅ User Approved!                               │
    │ - Cache credentials locally                     │
    │ - Route to MainContainer (home page)            │
    │ - User can now create emergencies               │
    └─────────────────────────────────────────────────┘


═══════════════════════════════════════════════════════════════════

            REJECTION FLOW (If Admin clicks "REJECT")

    Update users/abc123xyz789:
    - status: "rejected"
    - rejectionReason: "License expired"
    - updatedAt: Timestamp
            ↓
    Create notification with type: "rejection"
            ↓
    Mobile App detects status: "rejected"
            ↓
    ❌ Show rejection message
    Route to LoginView
    Clear all cached data
```

---

## 1.5. 🚑 AMBULANCE ASSIGNMENT WORKFLOW (MANDATORY FOR WEB TEAM)

**CRITICAL**: Users MUST be assigned to an ambulance BEFORE they can create emergencies.

```
┌────────────────────────────────────────────────────────────────┐
│ STEP 1: User Created (After Approval/Activation)               │
│ users/{uid}:                                                   │
│ {                                                              │
│   "uid": "user_a_001",                                        │
│   "name": "John Paramedic",                                   │
│   "status": "active",      ← User approved                    │
│   "ambulanceId": "",       ← EMPTY = UNASSIGNED              │
│   "hospitalId": "hosp_001"                                    │
│ }                                                              │
└────────────────────────────────────────────────────────────────┘
                              ↓
              [User logs in successfully]
                              ↓
┌────────────────────────────────────────────────────────────────┐
│ STEP 2: Mobile App Shows Assignment Status                     │
│ home_controller.dart line 82-86:                              │
│ ⏸️  Emergency sync PAUSED                                      │
│ ℹ️  "User NOT assigned to any ambulance. Awaiting assignment"  │
│ 🔴 Emergency button DISABLED                                  │
└────────────────────────────────────────────────────────────────┘
                              ↓
       [Web/Admin Dashboard: Dispatcher/Admin assigns user]
                              ↓
┌────────────────────────────────────────────────────────────────┐
│ STEP 3: Web Team UPDATES Ambulance Assignment                  │
│ HTTP PUT/POST: /api/users/{uid}/assign-ambulance              │
│ Body: {                                                         │
│   "ambulanceId": "amb_alpha_01",  ← Valid ambulance ID        │
│   "assignedBy": "admin_hosp_001"                              │
│ }                                                               │
│                                                                │
│ Backend writes to Firestore:                                  │
│ UPDATE users/{uid} → {                                        │
│   "ambulanceId": "amb_alpha_01",  ← NOW ASSIGNED              │
│   "assignedAt": Timestamp,        ← Assignment time           │
│   "assignedBy": "admin_hosp_001"  ← Who assigned              │
│ }                                                               │
└────────────────────────────────────────────────────────────────┘
                              ↓
         [Real-time Listener Detects Change]
                              ↓
┌────────────────────────────────────────────────────────────────┐
│ STEP 4: Mobile App Real-Time Update                            │
│ home_controller.dart _verifyUserAndStartSync():              │
│                                                                │
│ ✅ homeCtrl.ambulanceId updated                               │
│ ✅ Emergency sync RESUMES                                     │
│ ✅ Emergency button ENABLED                                   │
│ ✅ User can now create emergencies                            │
│ ✅ Emergencies include: assignedTo = user_a_001               │
└────────────────────────────────────────────────────────────────┘
```

### ⚠️ WEB TEAM REQUIREMENTS:

1. **Assignment Endpoint** (Required):
   - Method: `POST /api/users/{uid}/assign-ambulance`
   - Input: `{ "ambulanceId": "amb_alpha_01", "assignedBy": "admin_id" }`
   - Action: Write to `users/{uid}` with `ambulanceId` field
   - Validation: Ambulance must exist in `ambulances/` collection

2. **Unassignment Endpoint** (Optional):
   - Method: `POST /api/users/{uid}/unassign-ambulance`
   - Action: Set `ambulanceId` to empty string `""`
   - Effect: Mobile app pauses emergency sync

3. **Bulk Assignment** (Future Enhancement):
   - Assign multiple users to same ambulance
   - Track assignment history in subcollection: `users/{uid}/assignmentHistory/`

4. **Database Schema for Web**:

   ```javascript
   // users collection
   {
     uid: "user_a_001",
     name: "John Paramedic",
     email: "john@hospital.com",
     role: "paramedic",  // or "driver"
     status: "active",    // pending, active, suspended, rejected
     hospitalId: "hosp_001",
     ambulanceId: "amb_alpha_01",  // ← Main field to update
     assignedAt: Firebase.firestore.Timestamp,
     assignedBy: "admin_hosp_001",  // ← Track who assigned
     createdAt: Firebase.firestore.Timestamp,
     lastLogin: Firebase.firestore.Timestamp
   }
   ```

5. **Ambulances Collection** (Reference):
   ```javascript
   // ambulances collection - ambulance fleet
   {
     ambulanceId: "amb_alpha_01",
     hospitalId: "hosp_001",
     license_plate: "AMB-001",
     status: "active",      // active, inactive, maintenance
     capacity: 2,
     equipment: ["stretcher", "oxygen", "defibrillator"],
     lastMaintenance: Timestamp,
     createdAt: Timestamp
   }
   ```

---

## 2. EMERGENCY CREATION & DATA FLOW

```
┌─────────────────────────────────────────────────────────────────┐
│              PARAMEDIC CREATES EMERGENCY CASE                   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
    Paramedic taps "Create Emergency" → AI Triage Form
                              ↓
    Fill patient info, vitals, symptoms
    - Injury Area: "Head, Torso"
    - Consciousness: "Unconscious"
    - Pulse: "110 BPM"
    - BP: "150/90"
    - Symptoms: "Loss of consciousness, bleeding"
                              ↓
    AI Analysis:
    - Call AiService.analyzePatientData()
    - Returns: triageLevel: "RED", confidence: "HIGH"
                              ↓
    Hospital Ranking:
    - Get user's location via GPS
    - Query nearby hospitals
    - Rank by distance + AI recommendations
                              ↓
    User selects destination hospital
                              ↓
    Generate Case ID: "H-AMB01-12345"
    (H = Hospital initial, AMB01 = ambulance, 12345 = time hash)
                              ↓
┌──────────────────────────────────────────────────────────────────┐
│ CREATE emergencies/{caseId} document:                            │
│ {                                                                │
│   "id": "H-AMB01-12345",                                        │
│   "ambulanceId": "amb_alpha_01",                                │
│   "hospitalId": "hosp_001",                                     │
│   "assignedTo": "uid_paramedic_001",  ← CRITICAL FOR ISOLATION  │
│   "accidentType": "Traffic Accident",                           │
│   "injuryArea": "Head, Torso",                                  │
│   "symptoms": "Loss of consciousness, bleeding",                │
│   "consciousness": "Unconscious",                               │
│   "patientCondition": "Critical",                               │
│   "pupilResponse": "Non-reactive",                              │
│   "pulse": "110",                                               │
│   "bp": "150/90",                                               │
│   "spo2": "92",                                                 │
│   "allergies": "Penicillin",                                    │
│   "medications": "Aspirin daily",                               │
│   "triageLevel": "RED",  ← AI-determined                        │
│   "triageReason": "Critical vitals + unconscious",              │
│   "aiExtractionConfidence": "HIGH",                             │
│   "status": "REQUESTED",                                        │
│   "createdAt": Timestamp,                                       │
│   "livePhotoUrl": "https://storage.../photo.jpg"               │
│ }                                                                │
└──────────────────────────────────────────────────────────────────┘
                              ↓
    Trigger notifications to hospital admin
                              ↓
┌──────────────────────────────────────────────────────────────────┐
│ CREATE users/{admin_uid}/notifications/{notifId}:               │
│ {                                                                │
│   "title": "🚨 New Emergency",                                  │
│   "message": "Case H-AMB01-12345 dispatched to your hospital",  │
│   "type": "emergency",                                          │
│   "caseId": "H-AMB01-12345",                                    │
│   "isRead": false,                                              │
│   "createdAt": Timestamp                                        │
│ }                                                                │
└──────────────────────────────────────────────────────────────────┘
                              ↓
    WEB DASHBOARD: Real-time listener detects new case
    - Admin sees: "New Emergency Alert"
    - Can view full case details
    - Can update status, add notes
```

---

## 3. DATA ISOLATION ARCHITECTURE

```
SCENARIO: Two paramedics from same ambulance

┌──────────────────────────────────────┐  ┌──────────────────────────────────────┐
│ Paramedic A                          │  │ Paramedic B                          │
│ uid: user_a_001                      │  │ uid: user_b_001                      │
│ ambulanceId: amb_alpha_01            │  │ ambulanceId: amb_alpha_01            │
│ hospitalId: hosp_001                 │  │ hospitalId: hosp_001                 │
└──────────────────────────────────────┘  └──────────────────────────────────────┘
            ↓                                           ↓
    Creates Case #1:                          Creates Case #2:
    {                                         {
      "id": "H-AMB01-001",                    "id": "H-AMB01-002",
      "ambulanceId": "amb_alpha_01",          "ambulanceId": "amb_alpha_01",
      "assignedTo": "user_a_001",  ✅        "assignedTo": "user_b_001",  ✅
      ...                                     ...
    }                                       }
            ↓                                           ↓
    ┌─────────────────────────────────────────────────────────┐
    │              PARAMEDIC A'S QUERY                        │
    │  db.collection('emergencies')                           │
    │    .where('assignedTo', '==', 'user_a_001')            │
    │  Result: Only sees Case #1 ✅                          │
    └─────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────┐
    │              PARAMEDIC B'S QUERY                        │
    │  db.collection('emergencies')                           │
    │    .where('assignedTo', '==', 'user_b_001')            │
    │  Result: Only sees Case #2 ✅                          │
    └─────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────┐
    │            HOSPITAL ADMIN'S QUERY                       │
    │  db.collection('emergencies')                           │
    │    .where('hospitalId', '==', 'hosp_001')              │
    │  Result: Sees Both Case #1 and Case #2 ✅              │
    └─────────────────────────────────────────────────────────┘

✅ SECURITY: Each user only sees their own data
✅ ADMIN OVERRIDE: Admins see all hospital data
✅ NO DATA LEAKAGE: Impossible for Paramedic A to see Paramedic B's data
```

---

## 4. FIREBASE COLLECTIONS HIERARCHY

```
📦 Cloud Firestore Database
│
├─📂 hospitals/
│  ├─ hosp_001 (Hospital Document)
│  │  ├─ name: "City General Hospital"
│  │  ├─ status: "active"
│  │  ├─ lat: 40.7128
│  │  └─ lng: -74.0060
│  │
│  └─ hosp_002 (Hospital Document)
│
├─📂 users/
│  ├─ user_a_001 (Paramedic A)
│  │  ├─ name: "John Paramedic"
│  │  ├─ role: "paramedic"
│  │  ├─ status: "active"
│  │  ├─ hospitalId: "hosp_001"
│  │  │
│  │  └─📂 notifications/ (Subcollection)
│  │     ├─ notif_1629843200_abc (Notification 1)
│  │     └─ notif_1629843300_def (Notification 2)
│  │
│  ├─ user_b_001 (Paramedic B)
│  │  ├─ name: "Jane Driver"
│  │  ├─ role: "driver"
│  │  ├─ status: "pending"
│  │  │
│  │  └─📂 notifications/
│  │
│  └─ admin_hosp_001 (Hospital Admin)
│     ├─ name: "Admin User"
│     ├─ role: "hospital_admin"
│     ├─ status: "active"
│     │
│     └─📂 notifications/
│
├─📂 emergencies/
│  ├─ H-AMB01-12345 (Emergency Case)
│  │  ├─ assignedTo: "user_a_001"
│  │  ├─ status: "REQUESTED"
│  │  ├─ triageLevel: "RED"
│  │  └─ createdAt: Timestamp
│  │
│  └─ H-AMB02-67890 (Emergency Case)
│     ├─ assignedTo: "user_b_001"
│     ├─ status: "ONGOING"
│     └─ triageLevel: "YELLOW"
│
├─📂 devices/
│  ├─ device_tablet_001
│  │  ├─ ambulanceId: "amb_alpha_01"
│  │  ├─ status: "active"
│  │  └─ assignedUserId: "user_a_001"
│  │
│  └─ device_tablet_002
│
├─📂 ambulances/
│  ├─ amb_alpha_01
│  │  ├─ name: "Alpha-01"
│  │  ├─ hospitalId: "hosp_001"
│  │  └─ status: "active"
│  │
│  └─ amb_beta_01
│
└─📂 approvalQueue/
   ├─ approval_user_b_001_1629843200
   │  ├─ uid: "user_b_001"
   │  ├─ status: "pending"
   │  └─ hospitalId: "hosp_001"
   │
   └─ approval_user_c_002_1629844000
```

---

## 5. SECURITY RULES ENFORCEMENT MATRIX

```
┌────────────────────┬─────────────────┬──────────────────┬────────────────┐
│ User Type          │ Can Read Own Doc │ Can Read Others  │ Can Write      │
├────────────────────┼─────────────────┼──────────────────┼────────────────┤
│ Paramedic/Driver   │ ✅ Yes (users/) │ ❌ No            │ ✅ Own profile │
│                    │ ✅ Own emerg.   │ ❌ Others' cases │ ⚠️ Limited     │
├────────────────────┼─────────────────┼──────────────────┼────────────────┤
│ Hospital Admin     │ ✅ Yes          │ ✅ Hospital users│ ❌ No direct   │
│                    │ ✅ All hospital │ ✅ All hospital  │ (Cloud Func)   │
│                    │    emergencies  │    emergencies   │                │
├────────────────────┼─────────────────┼──────────────────┼────────────────┤
│ Anonymous          │ ❌ No           │ ❌ No            │ ❌ No          │
└────────────────────┴─────────────────┴──────────────────┴────────────────┘

FIRESTORE RULES APPLIED:

users/{uid}:
  ├─ read: if request.auth.uid == uid
  └─ update: if request.auth.uid == uid && status not changed

emergencies/{caseId}:
  ├─ read: if assignedTo == request.auth.uid  (Paramedic)
  │       OR hospitalId == user.hospitalId (Admin)
  └─ create: if assignedTo == request.auth.uid

approvalQueue/{docId}:
  └─ read: if user.role == 'hospital_admin'
```

---

## 6. REAL-TIME LISTENER FLOWS

```
APP LISTENERS (Mobile)

┌─ SplashController
│  └─ Listener: users/{uid}/status
│     └─ On change: Route based on status (pending/active/rejected)
│
├─ PendingApprovalView
│  └─ Listener: users/{uid}/status
│     └─ On change to "active": Route to MainContainer
│
├─ HomeController
│  ├─ Listener 1: users/{uid} (user profile)
│  └─ Listener 2: emergencies[assignedTo==uid]
│     └─ On change: Update emergency list in real-time
│
├─ NotificationController
│  └─ Listener: users/{uid}/notifications
│     └─ On new doc: Show in-app notification
│
└─ LiveCaseController
   └─ Listener: emergencies/{caseId}
      └─ On update: Refresh case details

WEB LISTENERS (Dashboard)

┌─ AdminDashboard
│  ├─ Listener 1: approvalQueue[hospitalId==X & status==pending]
│  │  └─ On change: Update pending approvals list
│  │
│  ├─ Listener 2: emergencies[hospitalId==X & status==ONGOING]
│  │  └─ On new doc: Alert admin, show on map
│  │
│  └─ Listener 3: users[hospitalId==X]
│     └─ On change: Update user list
```

---

## 7. TIMESTAMP FIELDS CONSISTENCY

```
All timestamps in Firestore use: firebase.firestore.FieldValue.serverTimestamp()
This ensures consistency across mobile and web

┌──────────────────────┐
│ users/{uid}          │
├──────────────────────┤
│ createdAt: ISO 8601  │ ← When user registered
│ updatedAt: ISO 8601  │ ← When profile last updated
│ lastLogin: ISO 8601  │ ← Last time user logged in
└──────────────────────┘

┌──────────────────────────┐
│ emergencies/{caseId}     │
├──────────────────────────┤
│ createdAt: ISO 8601      │ ← When case created
│ updatedAt: ISO 8601      │ ← When last update occurred
│ closedAt: ISO 8601 (null)│ ← When case closed/completed
└──────────────────────────┘

┌──────────────────────────┐
│ approvalQueue/{docId}    │
├──────────────────────────┤
│ createdAt: ISO 8601      │ ← When user applied
│ reviewedAt: ISO 8601     │ ← When admin reviewed (null if pending)
└──────────────────────────┘
```

---

## 8. CLOUD FUNCTIONS (Backend Processing)

```
RECOMMENDED CLOUD FUNCTIONS FOR PRODUCTION

1️⃣ createApprovalQueue Trigger
   Event: users/{uid} created with status="pending"
   Action:
      - Create approvalQueue/{docId}
      - Set notification flag

2️⃣ onUserApproved Trigger
   Event: users/{uid} updated with status="active"
   Action:
      - Send email: "You've been approved!"
      - Create notification document
      - Remove from approvalQueue
      - Log approval in audit trail

3️⃣ onUserRejected Trigger
   Event: users/{uid} updated with status="rejected"
   Action:
      - Send email: "Registration rejected: {reason}"
      - Create notification document
      - Clear cache keys
      - Log rejection in audit trail

4️⃣ onEmergencyCreated Trigger
   Event: emergencies/{caseId} created
   Action:
      - Send FCM notification to hospital admin
      - Create notification subcollection
      - Log to audit trail
      - Update ambulance status

5️⃣ onEmergencyStatusChanged Trigger
   Event: emergencies/{caseId}.status updated
   Action:
      - Notify assigned paramedic
      - Send FCM if status=="CLOSED"
      - Archive if older than 30 days
      - Update statistics
```

---

**This document is the single source of truth for backend architecture.**
**Share with: Web Team, Mobile Team, DevOps, QA**
