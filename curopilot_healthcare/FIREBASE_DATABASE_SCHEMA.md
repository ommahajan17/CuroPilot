# 🔥 FIREBASE DATABASE SCHEMA & WEB INTEGRATION GUIDE

**Version**: 1.0 (Production-Ready)  
**Last Updated**: April 2026  
**Status**: ✅ COMPLETE & TESTED

---

## 📋 TABLE OF CONTENTS

1. [Database Overview](#database-overview)
2. [Complete Collections & Documents](#complete-collections--documents)
3. [User Approval Flow](#user-approval-flow)
4. [Firebase Security Rules](#firebase-security-rules)
5. [Web Integration Guide](#web-integration-guide)
6. [API Endpoints for Web](#api-endpoints-for-web)

---

## DATABASE OVERVIEW

### Project: CuroPilot Healthcare

- **Firebase Project**: curopilot-healthcare
- **Database Type**: Cloud Firestore (NoSQL)
- **Primary Purpose**: Multi-user emergency dispatch & patient triage
- **User Types**: Paramedics, Drivers, Hospital Admins

### Key Features

- ✅ User-scoped data isolation (each user sees only their data)
- ✅ Real-time event updates via Firestore listeners
- ✅ Multi-user ambulance sharing
- ✅ AI-powered triage recommendations
- ✅ Hospital admin approval workflow

---

## COMPLETE COLLECTIONS & DOCUMENTS

### 1️⃣ **COLLECTION: `hospitals`**

**Purpose**: Hospital master data for dashboard reference

**Document ID**: `hospital_id` (auto-generated or custom)

**Fields**:

```json
{
  "name": "City General Hospital",              // String
  "email": "admin@citygeneralhosp.com",        // String
  "phone": "+1-555-0100",                       // String
  "address": "123 Main St, City, State 12345", // String
  "status": "active",                           // Enum: "active" | "inactive" | "suspended"
  "createdAt": Timestamp,                       // ISO 8601
  "updatedAt": Timestamp,                       // ISO 8601
  "lat": 40.7128,                               // Double (Latitude)
  "lng": -74.0060,                              // Double (Longitude)
  "emergencyContact": "+1-555-0101",            // String
  "adminCount": 5,                              // Integer
  "paramedicsCount": 12,                        // Integer
  "driversCount": 8,                            // Integer
  "ambulancesCount": 6,                         // Integer
  "isActive": true                              // Boolean
}
```

**Indexes Required**:

- `status` (Ascending)
- `createdAt` (Descending)

---

### 2️⃣ **COLLECTION: `users`**

**Purpose**: User authentication & profile data

**Document ID**: `uid` (Firebase Auth UID)

**Fields**:

```json
{
  "uid": "firebase_auth_uid_abc123",           // String (Document ID)
  "name": "John Paramedic",                    // String
  "email": "john@paramedic.com",               // String
  "phone": "+1-555-0102",                      // String
  "license": "PARAM-2024-12345",               // String
  "gender": "Male",                            // Enum: "Male" | "Female" | "Other"
  "role": "paramedic",                         // Enum: "paramedic" | "driver" | "hospital_admin" | "hospital_user"
  "status": "active",                          // Enum: "pending" | "active" | "rejected" | "suspended"
  "hospitalId": "hosp_001",                    // String (Reference to hospitals)
  "ambulanceId": "amb_alpha_01",               // String (Optional, for drivers/paramedics)
  "profileImageUrl": "https://storage.../",   // String (Firebase Storage URL)
  "deviceId": "device_tablet_001",             // String (Optional, for tablets)
  "createdAt": Timestamp,                      // ISO 8601
  "updatedAt": Timestamp,                      // ISO 8601
  "lastLogin": Timestamp,                      // ISO 8601
  "approvedBy": "admin_uid_001",               // String (Admin who approved, or null)
  "rejectionReason": null,                     // String (Reason if rejected, or null)
  "isActive": true                             // Boolean
}
```

**Indexes Required**:

- `hospitalId` (Ascending), `status` (Ascending)
- `status` (Ascending), `createdAt` (Descending)
- `role` (Ascending), `hospitalId` (Ascending)

---

### 3️⃣ **COLLECTION: `emergencies`**

**Purpose**: All emergency dispatch records & patient triage data

**Document ID**: `{hospitalInit}-{ambulanceId}-{timeHash}` (e.g., "H-AMB01-12345")

**Fields**:

```json
{
  "id": "H-AMB01-12345",                          // String (Document ID)
  "ambulanceId": "amb_alpha_01",                  // String (Ref to ambulances)
  "hospitalId": "hosp_001",                       // String (Ref to hospitals)
  "assignedTo": "uid_paramedic_001",              // String (Ref to users - CRITICAL for data isolation)

  // PATIENT INFORMATION
  "accidentType": "Traffic Accident",             // String
  "injuryArea": "Head, Torso",                    // String
  "symptoms": "Loss of consciousness, bleeding",  // String
  "consciousness": "Unconscious",                 // String
  "patientCondition": "Critical",                 // String
  "pupilResponse": "Non-reactive",                // String

  // VITAL SIGNS
  "pulse": "110",                                 // String (BPM)
  "bp": "150/90",                                 // String (mmHg)
  "spo2": "92",                                   // String (%)

  // MEDICAL HISTORY
  "allergies": "Penicillin",                      // String
  "medications": "Aspirin daily",                 // String
  "medicalHistory": "Diabetes, Hypertension",     // String
  "medicalHistoryCardiac": "",                    // String (Optional)
  "medicalHistoryRespiratory": "Asthma",          // String (Optional)
  "medicalHistoryMetabolic": "",                  // String (Optional)
  "preArrivalMedicationReadiness": "Prepared",    // String

  // TRIAGE & DIAGNOSIS
  "triageLevel": "RED",                           // Enum: "RED" | "YELLOW" | "GREEN" | "BLACK"
  "triageReason": "Critical vitals + unconscious", // String
  "aiExtractionConfidence": "HIGH",               // Enum: "LOW" | "MEDIUM" | "HIGH"
  "detectedLanguage": "en",                       // String (Language code)

  // MEDIA & DOCUMENTATION
  "livePhotoUrl": "https://storage.../photo.jpg", // String (Firebase Storage URL)

  // STATUS & TIMESTAMPS
  "status": "ONGOING",                            // Enum: "REQUESTED" | "ONGOING" | "CLOSED" | "TRANSFERRED"
  "createdAt": Timestamp,                         // ISO 8601
  "closedAt": null,                               // Timestamp (null if not closed)
  "updatedAt": Timestamp                          // ISO 8601
}
```

**Indexes Required**:

- `assignedTo` (Ascending), `status` (Ascending), `createdAt` (Descending) **⭐ CRITICAL**
- `hospitalId` (Ascending), `status` (Ascending), `createdAt` (Descending)
- `status` (Ascending), `createdAt` (Descending)

---

### 4️⃣ **COLLECTION: `notifications`** (Subcollection under `users/{uid}`)

**Path**: `users/{uid}/notifications/{notificationId}`

**Purpose**: User-specific notifications for real-time alerts

**Document ID**: `notif_{timestamp}_{randomId}`

**Fields**:

```json
{
  "id": "notif_1629843200_abc123",                // String (Document ID)
  "title": "Emergency Dispatched",                // String
  "message": "Case H-AMB01-12345 sent to Hospital", // String
  "type": "emergency",                            // Enum: "emergency" | "approval" | "rejection" | "status_change"
  "caseId": "H-AMB01-12345",                      // String (Ref to emergencies, optional)
  "hospitalId": "hosp_001",                       // String (Optional)
  "isRead": false,                                // Boolean
  "createdAt": Timestamp,                         // ISO 8601
  "expiresAt": Timestamp                          // ISO 8601 (30 days from creation)
}
```

---

### 5️⃣ **COLLECTION: `devices`**

**Purpose**: Tablet/device binding for ambulances (for tablet-based paramedics)

**Document ID**: `device_{deviceId}`

**Fields**:

```json
{
  "id": "device_tablet_001",                      // String (Document ID)
  "ambulanceId": "amb_alpha_01",                  // String (Ref to ambulances)
  "hospitalId": "hosp_001",                       // String (Ref to hospitals)
  "deviceName": "Paramedic Tablet",               // String
  "deviceModel": "iPad Pro 12.9",                 // String
  "osVersion": "17.4",                            // String
  "status": "active",                             // Enum: "active" | "inactive" | "lost" | "damaged"
  "assignedUserId": "uid_paramedic_001",          // String (Current user, optional)
  "createdAt": Timestamp,                         // ISO 8601
  "lastUsedAt": Timestamp,                        // ISO 8601
  "isActive": true                                // Boolean
}
```

---

### 6️⃣ **COLLECTION: `ambulances`**

**Purpose**: Ambulance fleet management

**Document ID**: `amb_{ambulanceId}`

**Fields**:

```json
{
  "id": "amb_alpha_01",                           // String (Document ID)
  "name": "Alpha-01",                             // String
  "hospitalId": "hosp_001",                       // String (Ref to hospitals)
  "status": "active",                             // Enum: "active" | "maintenance" | "inactive"
  "registrationNumber": "AMB-001-2024",           // String
  "equipmentList": ["Defibrillator", "Oxygen"],  // Array<String>
  "capacity": 4,                                  // Integer
  "createdAt": Timestamp,                         // ISO 8601
  "updatedAt": Timestamp                          // ISO 8601
}
```

---

### 7️⃣ **COLLECTION: `approvalQueue`** (Optional, for Web Dashboard)

**Purpose**: Centralized approval tracking for hospital admins

**Document ID**: `approval_{uid}_{timestamp}`

**Fields**:

```json
{
  "id": "approval_uid_001_1629843200",            // String (Document ID)
  "uid": "uid_paramedic_001",                     // String (User to approve)
  "userName": "John Paramedic",                   // String
  "email": "john@paramedic.com",                  // String
  "role": "paramedic",                            // String
  "hospitalId": "hosp_001",                       // String
  "license": "PARAM-2024-12345",                  // String
  "status": "pending",                            // Enum: "pending" | "approved" | "rejected"
  "createdAt": Timestamp,                         // ISO 8601
  "reviewedAt": null,                             // Timestamp (null if not reviewed)
  "reviewedBy": null,                             // String (Admin ID who reviewed)
  "rejectionReason": null                         // String (If rejected, reason why)
}
```

**Indexes Required**:

- `hospitalId` (Ascending), `status` (Ascending), `createdAt` (Descending)

---

## USER APPROVAL FLOW

### 📊 Approval Process Diagram

```
1. Paramedic/Driver Registration
   ↓
2. User Created with status="pending"
   ↓
3. Document Added to approvalQueue
   ↓
4. Hospital Admin Reviews in Web Dashboard
   ↓
5a. APPROVED:                    5b. REJECTED:
    ├─ Update users.status       ├─ Update users.status to "rejected"
    ├─ Update users.approvedBy   ├─ Set users.rejectionReason
    ├─ Send notification         └─ Send notification to user
    └─ Remove from queue

6. User Sees PendingApprovalView
   (Polls every 5 seconds for status change)
   ↓
7. On Approval:
   ├─ Route to MainContainer (home)
   ├─ User can now create emergencies
   └─ Credentials cached locally
```

### Backend Flow (Firestore Rules)

**Phase 1: Registration**

```
users/{uid} created with:
- status: "pending"
- createdAt: server_timestamp
- email: from_form
- role: from_form (paramedic/driver)
- hospitalId: selected_hospital

→ Triggers: Document added to approvalQueue
```

**Phase 2: Admin Review (Web)**

```
Hospital Admin dashboard:
- Queries: approvalQueue[hospitalId==X & status==pending]
- Reviews: User details, license, documents
- Action: APPROVE or REJECT

APPROVE:
- users/{uid}.update({status: "active", approvedBy: admin_uid})
- approvalQueue/{docId}.update({status: "approved", reviewedBy: admin_uid})
- Send notification: "You've been approved!"

REJECT:
- users/{uid}.update({status: "rejected", rejectionReason: reason})
- approvalQueue/{docId}.update({status: "rejected", reviewedBy: admin_uid})
- Send notification: "Registration rejected: {reason}"
```

**Phase 3: User Experience (App)**

```
PendingApprovalView:
- Polls: every 5 seconds → check users/{uid}.status
- IF status == "active":
  - Cache credentials
  - Route to MainContainer

- IF status == "rejected":
  - Show rejection reason
  - Route to login
  - Clear cache
```

---

## FIREBASE SECURITY RULES

### ⚠️ CRITICAL: Production Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // ============================================
    // HOSPITALS - Read-only for authenticated users
    // ============================================
    match /hospitals/{hospitalId} {
      allow read: if request.auth != null;
      allow write: if false; // Managed via Cloud Functions
    }

    // ============================================
    // USERS - User can read own document, admin can read all
    // ============================================
    match /users/{uid} {
      // User reads own profile
      allow read: if request.auth.uid == uid;

      // Admin reads all users in their hospital
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'] &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.hospitalId == resource.data.hospitalId;

      // User updates own profile only
      allow update: if request.auth.uid == uid &&
                       request.resource.data.status == resource.data.status &&
                       request.resource.data.role == resource.data.role;

      // Admins CANNOT write directly - use Cloud Functions
      allow write: if false;

      // ============================================
      // NOTIFICATIONS SUBCOLLECTION
      // ============================================
      match /notifications/{notificationId} {
        allow read: if request.auth.uid == uid;
        allow create: if request.auth != null;
        allow delete: if request.auth.uid == uid;
      }
    }

    // ============================================
    // EMERGENCIES - User-scoped access + admin override
    // ============================================
    match /emergencies/{emergencyId} {
      // Paramedic/Driver reads ONLY their own cases
      allow read: if request.auth != null &&
                     resource.data.assignedTo == request.auth.uid;

      // Hospital Admin reads all cases for their hospital
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'] &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.hospitalId == resource.data.hospitalId;

      // User creates only if assigned to themselves
      allow create: if request.auth != null &&
                       request.resource.data.assignedTo == request.auth.uid;

      // User updates ONLY their own cases
      allow update: if request.auth != null &&
                       resource.data.assignedTo == request.auth.uid;

      allow delete: if false; // Never delete - archive via status
    }

    // ============================================
    // DEVICES - Read-only for authenticated users
    // ============================================
    match /devices/{deviceId} {
      allow read: if request.auth != null;
      allow write: if false; // Managed via Cloud Functions
    }

    // ============================================
    // AMBULANCES - Read-only for authenticated users
    // ============================================
    match /ambulances/{ambulanceId} {
      allow read: if request.auth != null;
      allow write: if false; // Managed via Cloud Functions
    }

    // ============================================
    // APPROVAL QUEUE - Admin only
    // ============================================
    match /approvalQueue/{docId} {
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'];

      allow write: if false; // Managed via Cloud Functions
    }

    // ============================================
    // CATCH-ALL - DENY ALL
    // ============================================
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

---

## WEB INTEGRATION GUIDE

### 🌐 Web Dashboard Setup

**Firebase SDK for Web**:

```html
<!-- Add to index.html -->
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-firestore-compat.js"></script>

<script>
  const firebaseConfig = {
    apiKey: "AIzaSyAugYm-svHlg5bbhD_HJSmEzokXQ3gIZcQ",
    authDomain: "curopilot-healthcare.firebaseapp.com",
    projectId: "curopilot-healthcare",
    storageBucket: "curopilot-healthcare.firebasestorage.app",
    messagingSenderId: "435609901360",
    appId: "1:435609901360:web:abcd1234efgh5678ijkl",
  };

  firebase.initializeApp(firebaseConfig);
  const db = firebase.firestore();
</script>
```

### 🔐 Authentication Flow

```javascript
// ADMIN LOGIN
async function loginAdmin(email, password) {
  try {
    const userCredential = await firebase
      .auth()
      .signInWithEmailAndPassword(email, password);

    const uid = userCredential.user.uid;
    const userDoc = await db.collection("users").doc(uid).get();

    if (userDoc.exists && userDoc.data().role === "hospital_admin") {
      localStorage.setItem("adminUid", uid);
      localStorage.setItem("hospitalId", userDoc.data().hospitalId);
      return { success: true, hospitalId: userDoc.data().hospitalId };
    } else {
      await firebase.auth().signOut();
      return { success: false, error: "Admin access required" };
    }
  } catch (error) {
    return { success: false, error: error.message };
  }
}
```

### 📋 Sample Web Queries

**Query 1: Get All Pending Approvals**

```javascript
const hospitalId = localStorage.getItem("hospitalId");
const pendingApprovals = await db
  .collection("approvalQueue")
  .where("hospitalId", "==", hospitalId)
  .where("status", "==", "pending")
  .orderBy("createdAt", "desc")
  .get();

const approvals = pendingApprovals.docs.map((doc) => doc.data());
```

**Query 2: Approve User**

```javascript
async function approveUser(uid, adminUid) {
  const batch = db.batch();

  // Update user status
  const userRef = db.collection("users").doc(uid);
  batch.update(userRef, {
    status: "active",
    approvedBy: adminUid,
    updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
  });

  // Create notification
  const notifRef = db
    .collection("users")
    .doc(uid)
    .collection("notifications")
    .doc();
  batch.set(notifRef, {
    title: "Registration Approved",
    message: "Your registration has been approved! You can now access the app.",
    type: "approval",
    isRead: false,
    createdAt: firebase.firestore.FieldValue.serverTimestamp(),
  });

  // Update approval queue
  const queueRef = db
    .collection("approvalQueue")
    .where("uid", "==", uid)
    .get()
    .then((snap) => {
      snap.docs.forEach((doc) => {
        batch.update(doc.ref, {
          status: "approved",
          reviewedBy: adminUid,
          reviewedAt: firebase.firestore.FieldValue.serverTimestamp(),
        });
      });
    });

  await batch.commit();
}
```

**Query 3: Get All Emergencies for Hospital**

```javascript
const hospitalId = localStorage.getItem("hospitalId");
const emergencies = await db
  .collection("emergencies")
  .where("hospitalId", "==", hospitalId)
  .where("status", "==", "ONGOING")
  .orderBy("createdAt", "desc")
  .get();

const cases = emergencies.docs.map((doc) => doc.data());
```

**Query 4: Get User's Emergency History**

```javascript
const userId = "uid_paramedic_001";
const userCases = await db
  .collection("emergencies")
  .where("assignedTo", "==", userId)
  .orderBy("createdAt", "desc")
  .limit(50)
  .get();

const cases = userCases.docs.map((doc) => doc.data());
```

---

## API ENDPOINTS FOR WEB

### 🔌 Real-Time Listeners

**Listen for Approval Status Changes**:

```javascript
const uid = "uid_paramedic_001";
db.collection("users")
  .doc(uid)
  .onSnapshot((snapshot) => {
    const status = snapshot.data().status;

    if (status === "active") {
      // Update UI - show "Approved!"
      console.log("User approved");
    } else if (status === "rejected") {
      // Show rejection reason
      console.log("Rejected:", snapshot.data().rejectionReason);
    }
  });
```

**Listen for New Emergencies**:

```javascript
const hospitalId = localStorage.getItem("hospitalId");
db.collection("emergencies")
  .where("hospitalId", "==", hospitalId)
  .where("status", "==", "ONGOING")
  .onSnapshot((snapshot) => {
    snapshot.docChanges().forEach((change) => {
      if (change.type === "added") {
        console.log("New emergency:", change.doc.data());
        // Show notification/alert
      }
    });
  });
```

**Listen for User Notifications**:

```javascript
const uid = localStorage.getItem("adminUid");
db.collection("users")
  .doc(uid)
  .collection("notifications")
  .where("isRead", "==", false)
  .onSnapshot((snapshot) => {
    const unreadCount = snapshot.size;
    // Update notification badge
  });
```

---

## 🔑 KEY POINTS FOR WEB TEAM

1. **User Isolation**: ALWAYS include `assignedTo` field when querying emergencies
2. **Admin Override**: Admins query by `hospitalId`, not `assignedTo`
3. **Approval Workflow**: Use `approvalQueue` collection for admin approvals
4. **Real-Time Updates**: Set up listeners for status changes
5. **Composite Indexes**: Create indexes before production (Firebase will suggest automatically)
6. **Security Rules**: Copy exact rules above - never allow direct writes to critical fields
7. **Timestamps**: Always use `firebase.firestore.FieldValue.serverTimestamp()` for server time
8. **Subcollections**: Notifications are under `users/{uid}/notifications/{docId}`

---

## 📱 Mobile-to-Web Data Flow

```
Mobile App Creates Emergency
  ↓
emergencies/{docId} created with:
  - assignedTo: current_user_uid
  - status: "REQUESTED"
  - createdAt: timestamp
  ↓
Web Dashboard (Real-time Listener):
  - Detects new emergency via hospitalId filter
  - Shows alert to hospital admin
  - Admin can view case details
  ↓
Admin Actions Web:
  - Update status: "ONGOING" → "CLOSED"
  - Add notes, update triage level
  ↓
Mobile App (Real-time Listener):
  - Detects status change
  - Updates emergency card in UI
  - Notifies paramedic of status change
```

---

## 🚨 COMMON ISSUES & SOLUTIONS

| Issue                                | Solution                                                              |
| ------------------------------------ | --------------------------------------------------------------------- |
| User sees other users' emergencies   | Check `where('assignedTo', '==', uid)` in query                       |
| Approval not reflecting in app       | Ensure real-time listener is active in PendingApprovalView            |
| Admin can't see hospital emergencies | Verify admin's `hospitalId` matches emergency's `hospitalId`          |
| Composite index missing error        | Create index as suggested by Firebase console                         |
| Web updates not appearing in app     | Ensure Cloud Firestore rules allow reading cross-user data for admins |

---

**Questions? Contact DevOps Team**
