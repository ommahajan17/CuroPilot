# 🚀 FIREBASE PRODUCTION SETUP & CONFIGURATION

**Version**: 2.0 (Production-Grade with Assignment Workflow)  
**Last Updated**: April 19, 2026  
**Status**: ✅ PRODUCTION READY - AMBULANCE ASSIGNMENT ENFORCED

---

## 📋 CRITICAL PRODUCTION REQUIREMENTS

### 🔐 Assignment Workflow (MANDATORY)

**User → Ambulance Assignment Flow**:

```
1. User created with: ambulanceId = "" (EMPTY - not assigned)
2. Admin approves user → User can log in
3. User logs in → Home screen shows "Awaiting Assignment"
4. Admin/Dispatcher assigns user to ambulance:
   - UPDATE users/{uid} → ambulanceId = "amb_alpha_01"
5. User sees ambulance ID on home
6. ONLY THEN can user create emergencies
```

**Why**: Prevents default IDs and ensures ambulance assignment is mandatory before any operations.

---

## ✅ COMPOSITE INDEXES (MUST CREATE)

### Index 1️⃣: Emergency Queries for Paramedics

```
Collection: emergencies
Field 1: assignedTo (Ascending)
Field 2: status (Ascending)
Field 3: createdAt (Descending)

Status: ⚠️ REQUIRED - Prevents "index required" errors
Query: db.collection('emergencies')
         .where('assignedTo', '==', userId)
         .where('status', whereIn: ['REQUESTED', 'ONGOING', 'TRANSFERRED'])
         .orderBy('status')
         .orderBy('createdAt', descending: true)
```

### Index 2️⃣: Emergency Queries for Hospital Admins

```
Collection: emergencies
Field 1: hospitalId (Ascending)
Field 2: status (Ascending)
Field 3: createdAt (Descending)

Status: ⚠️ REQUIRED - For admin dashboard
Query: db.collection('emergencies')
         .where('hospitalId', '==', hospitalId)
         .where('status', whereIn: ['REQUESTED', 'ONGOING', 'TRANSFERRED'])
         .orderBy('status')
         .orderBy('createdAt', descending: true)
```

### Index 3️⃣: Approval Queue Queries

```
Collection: approvalQueue
Field 1: hospitalId (Ascending)
Field 2: status (Ascending)
Field 3: createdAt (Descending)

Status: ⚠️ REQUIRED - For admin approval dashboard
Query: db.collection('approvalQueue')
         .where('hospitalId', '==', hospitalId)
         .where('status', '==', 'pending')
         .orderBy('createdAt', descending: true)
```

### Index 4️⃣: User Queries by Status

```
Collection: users
Field 1: hospitalId (Ascending)
Field 2: status (Ascending)
Field 3: createdAt (Descending)

Status: ⚠️ REQUIRED - For user management
Query: db.collection('users')
         .where('hospitalId', '==', hospitalId)
         .where('status', '==', 'active')
         .orderBy('createdAt', descending: true)
```

---

## 🔑 HOW TO CREATE INDEXES IN FIREBASE CONSOLE

### Method 1: Automatic (Recommended)

```
1. Open Firebase Console
2. Go to Firestore Database → Indexes tab
3. Run the app/web dashboard
4. Trigger queries that need indexes
5. Firebase console shows: "Creating this index..."
6. Click "Create Index" button
7. Wait 2-5 minutes for creation
8. Status changes to "Enabled" ✅
```

### Method 2: Manual

```
1. Firebase Console → Firestore Database → Indexes
2. Click "Create Index"
3. Select Collection: "emergencies"
4. Add Fields:
   - Field: assignedTo (Ascending)
   - Field: status (Ascending)
   - Field: createdAt (Descending)
5. Click "Create"
6. Repeat for other 3 indexes
```

---

## 🏗️ FIRESTORE SCHEMA UPDATES

### Updated `users` Collection (Assignment Field)

```json
{
  "uid": "firebase_auth_uid_abc123",
  "name": "John Paramedic",
  "email": "john@paramedic.com",
  "role": "paramedic",
  "status": "active",
  "hospitalId": "hosp_001",

  "ambulanceId": "amb_alpha_01",  // ✅ MANDATORY FOR EMERGENCY CREATION
                                   // Empty string ("") = Unassigned

  "createdAt": Timestamp,
  "updatedAt": Timestamp,
  "lastLogin": Timestamp,

  "assignmentStatus": "assigned",  // ✅ NEW FIELD
                                    // Values: "unassigned" | "assigned" | "on_break" | "inactive"

  "assignedAt": Timestamp          // ✅ NEW FIELD - When ambulance was assigned
}
```

### Updated `emergencies` Collection (No Changes)

**All emergency queries now require**:

```javascript
// Paramedic: Must have assignedTo field
.where('assignedTo', '==', userId)

// Admin: Must have hospitalId field
.where('hospitalId', '==', hospitalId)

// Status filter (REQUIRED for this data volume)
.where('status', whereIn: ['REQUESTED', 'ONGOING', 'TRANSFERRED'])
```

---

## ⚠️ VALIDATION LOGIC IN APP

### Backend Validation (home_controller.dart)

**Before Emergency Creation**:

```dart
// ✅ CORRECT - Validates assignment
if (homeCtrl.ambulanceId.value.isEmpty) {
  Get.snackbar(
    'rig_unassigned'.tr,
    'Please wait for ambulance assignment',
    backgroundColor: Colors.red.shade900
  );
  return; // Block emergency creation
}

// ✅ CORRECT - At dispatch time, verify again
String ambId = homeCtrl.ambulanceId.value;
if (ambId.isEmpty) {
  throw Exception("Critical: Ambulance ID is empty at dispatch time");
}
```

**❌ WRONG - What NOT to do**:

```dart
// WRONG: Default to amb_alpha_01
if (ambId.isEmpty) ambId = "amb_alpha_01"; // ❌ NEVER!

// WRONG: Use fallback placeholder
if (ambId.isEmpty) ambId = "UNASSIGNED_RIG"; // ❌ NEVER!

// WRONG: Allow empty ID creation
String caseId = "H--12345"; // ❌ Malformed
```

---

## 🔒 UPDATED FIREBASE SECURITY RULES

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // ✅ UPDATED: Check ambulanceId assignment
    match /users/{uid} {
      allow read: if request.auth.uid == uid;
      allow read: if request.auth != null &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'];

      allow update: if request.auth.uid == uid &&
                       (request.resource.data.ambulanceId == resource.data.ambulanceId ||
                        request.resource.data.ambulanceId == ""); // Allow unassign only
    }

    // ✅ CRITICAL: Emergencies MUST have assignedTo or hospitalId
    match /emergencies/{emergencyId} {
      // Paramedic: Read ONLY their assigned cases
      allow read: if request.auth != null &&
                     resource.data.assignedTo == request.auth.uid;

      // Admin: Read hospital cases
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'] &&
                     resource.data.hospitalId == get(/databases/$(database)/documents/users/$(request.auth.uid)).data.hospitalId;

      // ✅ CRITICAL: Cannot create without assignedTo AND hospitalId
      allow create: if request.auth != null &&
                       request.resource.data.assignedTo == request.auth.uid &&
                       request.resource.data.hospitalId != null &&
                       request.resource.data.ambulanceId != null &&
                       request.resource.data.status == "REQUESTED";

      // Only user can update their own cases
      allow update: if request.auth != null &&
                       resource.data.assignedTo == request.auth.uid;

      allow delete: if false; // Never delete - archive via status
    }

    // ✅ HOSPITALS: Public read for registration
    match /hospitals/{hospitalId} {
      allow read: if request.auth != null; // Authenticated users can read hospitals
      allow read: if true; // Allow unauthenticated read for registration
    }

    // ✅ AMBULANCES: Hospital admins can manage, paramedics can read assigned
    match /ambulances/{ambulanceId} {
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin', 'paramedic'];
      allow write: if request.auth != null &&
                      exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'];
    }

    // ✅ DEVICES: Hospital admins can manage, paramedics can read assigned
    match /devices/{deviceId} {
      allow read: if request.auth != null &&
                     exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin', 'paramedic'];
      allow write: if request.auth != null &&
                      exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['hospital_admin'];
    }

    // ✅ NOTIFICATIONS: Users can read/write their own notifications
    match /users/{userId}/notifications/{notificationId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## 📱 MOBILE APP BEHAVIOR

### Home Screen Display (Updated)

```dart
// ✅ Show assignment status
if (homeCtrl.ambulanceId.value.isEmpty) {
  // Show: "⏳ Awaiting Ambulance Assignment"
  // Button: Disabled (Create Emergency button grayed out)
  showPlaceholder("Awaiting Assignment");
} else {
  // Show: "✅ Assigned: Ambulance [amb_alpha_01]"
  // Button: Enabled (Create Emergency button active)
  showAmbulanceInfo(homeCtrl.ambulanceId.value);
}
```

### Emergency Creation Flow (Updated)

```
1. User logs in
   ↓
2. Check ambulanceId from users/{uid}
   ├─ If empty: Show "Awaiting Assignment" placeholder
   └─ If assigned: Show create emergency button
   ↓
3. User taps "Create Emergency"
   ↓
4. Validate: ambulanceId != empty (again)
   ├─ If empty: Reject with snackbar
   └─ If assigned: Proceed
   ↓
5. Select hospital & triage info
   ↓
6. At dispatch: Final validation
   ├─ ambulanceId must not be empty
   └─ hospitalId must not be empty
   ↓
7. Create emergency with:
   - assignedTo: currentUserId ✅
   - ambulanceId: assigned ambulance ✅
   - hospitalId: selected hospital ✅
```

---

## 🌐 WEB DASHBOARD IMPLEMENTATION

### Assignment Management (Admin Feature)

```javascript
// Web: Assign user to ambulance
async function assignUserToAmbulance(userId, ambulanceId, adminUid) {
  const batch = db.batch();

  // 1. Update user document
  const userRef = db.collection("users").doc(userId);
  batch.update(userRef, {
    ambulanceId: ambulanceId,
    assignmentStatus: "assigned",
    assignedAt: firebase.firestore.FieldValue.serverTimestamp(),
    updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
  });

  // 2. Create notification for user
  const notifRef = db
    .collection("users")
    .doc(userId)
    .collection("notifications")
    .doc();
  batch.set(notifRef, {
    title: "Ambulance Assigned",
    message: `You have been assigned to ambulance ${ambulanceId}`,
    type: "assignment",
    isRead: false,
    createdAt: firebase.firestore.FieldValue.serverTimestamp(),
  });

  // 3. Log assignment in audit trail
  const auditRef = db.collection("auditLog").doc();
  batch.set(auditRef, {
    action: "ASSIGN_AMBULANCE",
    userId: userId,
    ambulanceId: ambulanceId,
    adminUid: adminUid,
    timestamp: firebase.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
}

// Web: Unassign user from ambulance
async function unassignUserFromAmbulance(userId, adminUid) {
  const batch = db.batch();

  const userRef = db.collection("users").doc(userId);
  batch.update(userRef, {
    ambulanceId: "", // Empty = unassigned
    assignmentStatus: "unassigned",
    updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
}
```

---

## 🚑 AMBULANCE COLLECTION SCHEMA (For Web Team)

### Ambulance Document Structure

```javascript
// Collection: ambulances
// Document: amb_alpha_01

{
  // Identity
  "ambulanceId": "amb_alpha_01",           // Primary key (must match Firestore doc ID)
  "license_plate": "AMB-001",              // Vehicle registration

  // Hospital Association
  "hospitalId": "hosp_001",                // Which hospital owns this ambulance

  // Status & Operations
  "status": "active",                      // active | inactive | maintenance
  "currentLocation": {                     // Real-time GPS location
    "latitude": 40.7128,
    "longitude": -74.0060,
    "lastUpdated": Timestamp
  },

  // Capacity & Equipment
  "capacity": 2,                           // Passengers capacity
  "equipment": [                           // Available medical equipment
    "stretcher",
    "oxygen_tank",
    "defibrillator",
    "first_aid_kit",
    "heart_monitor"
  ],

  // Maintenance Tracking
  "lastMaintenance": Timestamp,            // Last service date
  "nextMaintenanceDate": Timestamp,        // Scheduled maintenance
  "fuelLevel": 85,                         // Percentage (0-100)

  // Assignment Tracking
  "assignedUsers": [                       // Array of user UIDs currently assigned
    "user_a_001",
    "user_b_002"
  ],
  "assignedTeam": "Team-Alpha",            // Shift/team assignment

  // Audit Trail
  "createdAt": Timestamp,
  "updatedAt": Timestamp,
  "createdBy": "admin_hosp_001"
}
```

### WEB API REQUIREMENTS FOR AMBULANCE MANAGEMENT:

```javascript
// 1. CREATE AMBULANCE
POST /api/hospitals/{hospitalId}/ambulances
Body: {
  "license_plate": "AMB-001",
  "capacity": 2,
  "equipment": ["stretcher", "oxygen_tank", "defibrillator"]
}

// 2. LIST AMBULANCES
GET /api/hospitals/{hospitalId}/ambulances?status=active

// 3. UPDATE AMBULANCE STATUS
PATCH /api/ambulances/{ambulanceId}
Body: {
  "status": "maintenance",
  "currentLocation": { "latitude": 40.7128, "longitude": -74.0060 }
}

// 4. ASSIGN USER TO AMBULANCE (Critical!)
POST /api/users/{userId}/assign-ambulance
Body: {
  "ambulanceId": "amb_alpha_01",
  "assignedBy": "admin_hosp_001"
}
Firestore: UPDATE users/{userId} → { ambulanceId: "amb_alpha_01" }

// 5. UNASSIGN USER
POST /api/users/{userId}/unassign-ambulance
Firestore: UPDATE users/{userId} → { ambulanceId: "" }

// 6. GET AMBULANCE WITH ASSIGNED USERS
GET /api/ambulances/{ambulanceId}
Response: {
  ...ambulanceData,
  "assignedUsers": [
    { "uid": "user_a_001", "name": "John Paramedic" },
    { "uid": "user_b_002", "name": "Jane Driver" }
  ]
}
```

---

## 🧪 TESTING CHECKLIST

### ✅ Assignment Validation Tests

```
Test 1: Unassigned User Cannot Create Emergency
├─ Create user with ambulanceId = ""
├─ User logs in
├─ Tap "Create Emergency" button
└─ ✅ Should show: "rig_unassigned" error

Test 2: Assigned User Can Create Emergency
├─ Assign user to ambulance: amb_alpha_01
├─ User logs in
├─ Tap "Create Emergency" button
├─ Select hospital & complete triage
└─ ✅ Should create case with assignedTo = userId

Test 3: Reassign Ambulance
├─ Unassign user (ambulanceId = "")
├─ User logs in
├─ Verify emergency button disabled
├─ Admin assigns to new ambulance
├─ App detects change (real-time listener)
└─ ✅ Emergency button should enable

Test 4: Multiple Users, One Ambulance
├─ Paramedic A assigned to amb_alpha_01
├─ Paramedic B assigned to amb_alpha_01
├─ Paramedic A creates case
├─ Paramedic B views cases
└─ ✅ Paramedic B should see ONLY B's cases (assignedTo filter)
```

### ✅ Composite Index Tests

```
Test 1: Paramedic Emergency Query
├─ Query: emergencies where assignedTo==userId
├─ With: status in [REQUESTED, ONGOING, TRANSFERRED]
├─ OrderBy: status, createdAt desc
└─ ✅ Should complete in <500ms

Test 2: Admin Emergency Query
├─ Query: emergencies where hospitalId==hosp_001
├─ With: status in [REQUESTED, ONGOING, TRANSFERRED]
├─ OrderBy: status, createdAt desc
└─ ✅ Should complete in <500ms

Test 3: Approval Queue Query
├─ Query: approvalQueue where hospitalId==hosp_001, status==pending
├─ OrderBy: createdAt desc
└─ ✅ Should complete instantly

Test 4: Load Testing
├─ Create 1000 emergencies across multiple paramedics
├─ Query with 10 concurrent users
├─ Measure response time
└─ ✅ Should maintain <1 second response time
```

---

## 📊 FIREBASE CONSOLE VALIDATION

### Before Production Launch, Verify:

**Database Status**:

- [ ] Firestore database created
- [ ] All 4 composite indexes showing "Enabled" ✅
- [ ] No "index_required" errors in Logs
- [ ] No "PERMISSION_DENIED" errors

**Security**:

- [ ] Security rules deployed
- [ ] Test mode disabled
- [ ] Only service account and auth users can access
- [ ] CORS headers configured (for web)

**Data Validation**:

- [ ] Sample users have assigned ambulanceIds
- [ ] Sample emergencies have assignedTo field
- [ ] Sample emergencies have status in allowed values

**Performance**:

- [ ] Database operations <500ms
- [ ] Real-time listeners active
- [ ] No quota warnings
- [ ] Backup enabled

---

## 🔍 DEBUGGING: "Index Required" Error

**Problem**: Query fails with "The query requires an index"

**Solution**:

```
1. Open Firebase Console
2. Go to Firestore Database → Indexes
3. Look for new "Failed" indexes
4. Click "Create Index" on failed ones
5. Wait 2-5 minutes
6. Refresh - should show "Enabled"
7. Re-run query
8. Should work now ✅
```

**Why it happens**:

- Composite queries with 2+ WHERE clauses + ORDER BY need indexes
- Firestore suggests them automatically
- Must be created manually in console

---

## 📱 SAMPLE QUERIES (Copy-Paste Ready)

### Query 1: Paramedic's Emergencies

```dart
Future<List<EmergencyModel>> getMyEmergencies() async {
  String userId = box.read('uid');
  if (userId.isEmpty) return [];

  final snapshot = await _firestore
      .collection('emergencies')
      .where('assignedTo', isEqualTo: userId)
      .where('status', whereIn: ['REQUESTED', 'ONGOING', 'TRANSFERRED'])
      .orderBy('status', descending: false)
      .orderBy('createdAt', descending: true)
      .get();

  return snapshot.docs
      .map((doc) => EmergencyModel.fromMap(doc.data(), doc.id))
      .toList();
}
```

### Query 2: Admin's Hospital Emergencies

```javascript
// Web/JavaScript
const getHospitalEmergencies = async (hospitalId) => {
  const snapshot = await db
    .collection("emergencies")
    .where("hospitalId", "==", hospitalId)
    .where("status", "in", ["REQUESTED", "ONGOING", "TRANSFERRED"])
    .orderBy("status", "asc")
    .orderBy("createdAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    id: doc.id,
    ...doc.data(),
  }));
};
```

---

## ✅ DEPLOYMENT CHECKLIST

- [ ] All 4 composite indexes created and "Enabled"
- [ ] Security rules deployed
- [ ] Flutter app updated with assignment validation
- [ ] Web dashboard assignment feature implemented
- [ ] Real-time listener for assignment changes working
- [ ] Error messages translated (if multi-language)
- [ ] User testing completed
- [ ] Load testing passed (10+ concurrent users)
- [ ] Backup configured
- [ ] Monitoring set up

---

**Status**: ✅ **PRODUCTION READY**  
**Next Step**: Deploy indexes, then launch app update
