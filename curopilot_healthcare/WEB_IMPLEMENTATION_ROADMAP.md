# 🛣️ WEB IMPLEMENTATION ROADMAP

**Target**: Complete web dashboard for CuroPilot Healthcare  
**Timeline**: 4-6 weeks for production  
**Team Size**: Minimum 2 developers

---

## 📋 PHASE 1: SETUP & AUTHENTICATION (Week 1)

### 1.1 Firebase Setup

- [ ] Create Firebase web project from config
- [ ] Initialize Firestore database
- [ ] Copy security rules to Firestore console
- [ ] Create composite indexes (accept Firebase suggestions)
- [ ] Enable Email+Password authentication method

**Deliverable**: Firebase console ready, all indexes created

### 1.2 Web Application Base

- [ ] Create React/Vue/Angular project
- [ ] Install Firebase SDK
- [ ] Set up environment variables (.env file)
- [ ] Create authentication context/store
- [ ] Implement login form with email + password

**Code Example** (React):

```jsx
// App.jsx
import { useEffect, useState } from "react";
import { onAuthStateChanged } from "firebase/auth";
import { auth } from "./firebase";

function App() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    onAuthStateChanged(auth, (currentUser) => {
      setUser(currentUser);
      setLoading(false);
    });
  }, []);

  if (loading) return <div>Loading...</div>;
  return <div>{user ? <Dashboard /> : <Login />}</div>;
}
```

### 1.3 Admin Authentication Flow

- [ ] Hospital admin login verification
- [ ] Role check (must be "hospital_admin")
- [ ] Store hospitalId in localStorage
- [ ] Create protected routes (require admin role)
- [ ] Logout functionality

**Security Check**: Verify user.role == "hospital_admin" before granting access

---

## 📊 PHASE 2: APPROVAL WORKFLOW DASHBOARD (Week 2)

### 2.1 Pending Approvals List

- [ ] Create "Pending Approvals" page
- [ ] Query `approvalQueue[hospitalId==X & status==pending]`
- [ ] Display table with columns:
  - User name
  - Email
  - Role (paramedic/driver)
  - License number
  - Applied date
  - Action buttons (Approve/Reject)

**Query**:

```javascript
const pendingApprovals = await db
  .collection("approvalQueue")
  .where("hospitalId", "==", hospitalId)
  .where("status", "==", "pending")
  .orderBy("createdAt", "desc")
  .get();
```

### 2.2 Approval Action Handlers

- [ ] Implement "Approve" button
  - Calls `approveUser(uid, adminUid)` function
  - Updates `users/{uid}.status` → "active"
  - Creates notification for user
  - Updates `approvalQueue` status → "approved"
- [ ] Implement "Reject" button
  - Show modal for rejection reason
  - Calls `rejectUser(uid, adminUid, reason)` function
  - Updates `users/{uid}.status` → "rejected"
  - Stores rejection reason
  - Creates notification with reason

**Code Example**:

```jsx
const handleApprove = async (uid) => {
  const batch = db.batch();

  const userRef = db.collection("users").doc(uid);
  batch.update(userRef, {
    status: "active",
    approvedBy: currentAdminUid,
  });

  // Create notification
  const notifRef = db
    .collection("users")
    .doc(uid)
    .collection("notifications")
    .doc();
  batch.set(notifRef, {
    title: "Registration Approved",
    message: "Your registration has been approved!",
    type: "approval",
    isRead: false,
    createdAt: serverTimestamp(),
  });

  await batch.commit();
  // Refresh list
};
```

### 2.3 Approved Users List

- [ ] Show historical approvals
- [ ] Query `users[hospitalId==X & status==active]`
- [ ] Display columns:
  - Name, Email, Role, Approved date, Approved by
  - Option to suspend/deactivate

---

## 🚨 PHASE 3: EMERGENCY MANAGEMENT DASHBOARD (Week 2-3)

### 3.1 Active Emergencies Map & List

- [ ] Create map view (Google Maps API)
- [ ] Plot ambulances/cases on map
- [ ] Create list view with real-time updates
- [ ] Display emergency info:
  - Case ID
  - Patient condition
  - Triage level (color-coded)
  - Ambulance location
  - Assigned paramedic
  - Time elapsed

**Query**:

```javascript
const activeEmergencies = await db
  .collection("emergencies")
  .where("hospitalId", "==", hospitalId)
  .where("status", "in", ["REQUESTED", "ONGOING"])
  .orderBy("createdAt", "desc")
  .get();
```

### 3.2 Real-Time Updates

- [ ] Set up Firestore listener
- [ ] Listen for new emergencies
- [ ] Listen for status changes
- [ ] Show notifications/alerts
- [ ] Auto-refresh case list

**Code Example**:

```javascript
const unsubscribe = db
  .collection("emergencies")
  .where("hospitalId", "==", hospitalId)
  .where("status", "in", ["REQUESTED", "ONGOING"])
  .onSnapshot((snapshot) => {
    snapshot.docChanges().forEach((change) => {
      if (change.type === "added") {
        // NEW case - show alert
        showAlert(`New emergency: ${change.doc.data().id}`);
      } else if (change.type === "modified") {
        // Case updated - refresh map
        updateMapMarkers();
      }
    });
  });
```

### 3.3 Case Details & Management

- [ ] Click case → View full details modal
- [ ] Show all patient information
- [ ] Show vitals (pulse, BP, SpO2)
- [ ] Display triage assessment
- [ ] Show photos/media
- [ ] Update case status:
  - REQUESTED → ONGOING
  - ONGOING → CLOSED
  - ONGOING → TRANSFERRED

### 3.4 Case History & Closed Cases

- [ ] Show closed/archived cases
- [ ] Search/filter by:
  - Date range
  - Paramedic
  - Triage level
  - Hospital destination
- [ ] Export to PDF

---

## 👥 PHASE 4: USER MANAGEMENT DASHBOARD (Week 3)

### 4.1 Active Users List

- [ ] Show all active users in hospital
- [ ] Filter by role (paramedic/driver)
- [ ] Display columns:
  - Name, Email, Role, License, Ambulance, Last login
- [ ] Actions: View profile, Suspend, Deactivate

**Query**:

```javascript
const activeUsers = await db
  .collection("users")
  .where("hospitalId", "==", hospitalId)
  .where("status", "==", "active")
  .orderBy("lastLogin", "desc")
  .get();
```

### 4.2 User Profile Page

- [ ] View user details
- [ ] Edit profile (for admin)
- [ ] Change role/assignment
- [ ] Assign to ambulance
- [ ] View user's case history

### 4.3 Ambulance Management

- [ ] Show all ambulances
- [ ] Display assigned paramedic/driver
- [ ] Current status (active/maintenance)
- [ ] View ambulance case history
- [ ] Manage equipment list

---

## 🔧 PHASE 5: REPORTING & ANALYTICS (Week 4-5)

### 5.1 Dashboard Statistics

- [ ] Total emergencies today
- [ ] Average response time
- [ ] Triage distribution (RED/YELLOW/GREEN)
- [ ] Active users online
- [ ] Pending approvals count

### 5.2 Reports

- [ ] Emergency reports (date range)
- [ ] User performance reports
- [ ] Response time trends
- [ ] Peak hours analysis
- [ ] Export to CSV/PDF

### 5.3 Activity Logs

- [ ] Log all admin actions
- [ ] Log all approvals/rejections
- [ ] Audit trail for compliance
- [ ] Search logs by user/date

---

## 🧪 PHASE 6: TESTING & OPTIMIZATION (Week 5-6)

### 6.1 Unit Testing

- [ ] Test all Firebase queries
- [ ] Test authentication flows
- [ ] Test data validation
- [ ] Mock Firebase for unit tests

### 6.2 Integration Testing

- [ ] End-to-end approval flow
- [ ] Real-time updates with actual data
- [ ] Error handling
- [ ] Network failure handling

### 6.3 Performance Optimization

- [ ] Optimize Firestore queries (indexes)
- [ ] Implement pagination for large lists
- [ ] Lazy load images
- [ ] Cache frequently accessed data
- [ ] Minimize re-renders (React)

### 6.4 Security Review

- [ ] Verify all security rules are enforced
- [ ] Test data isolation (no cross-hospital data leakage)
- [ ] Test role-based access control
- [ ] Penetration testing

### 6.5 Load Testing

- [ ] Test with multiple concurrent users
- [ ] Test with high emergency volume
- [ ] Monitor Firebase quotas
- [ ] Optimize database queries

---

## 📚 DEVELOPMENT PRIORITIES

### Priority 1 (CRITICAL)

1. Phase 1: Authentication & setup
2. Phase 2: Approval workflow
3. Phase 3: Emergency dashboard (real-time listener)

**Why**: Mobile app depends on these for production use

### Priority 2 (HIGH)

1. Phase 4: User management
2. Phase 5.1: Basic statistics

**Why**: Hospital needs these for daily operations

### Priority 3 (MEDIUM)

1. Phase 5.2-5.3: Reports and logs
2. Phase 6: Testing and optimization

**Why**: Nice-to-have but not blocking launch

---

## 🎯 TESTING SCENARIOS

### Approval Workflow Testing

```
1. Create new user in app (paramedic)
   - Status should be "pending"
2. Web dashboard shows in pending approvals
   - User appears in approvalQueue list
3. Admin clicks "Approve"
   - User document status → "active"
   - Notification created for user
   - Disappears from pending list
4. Mobile app refreshes
   - Detects status change
   - Routes to home page
5. User can now create emergencies ✅
```

### Data Isolation Testing

```
1. Log in as Paramedic A
2. Create Emergency Case #1
3. Log out, log in as Paramedic B
4. View emergencies
   - Paramedic B should NOT see Case #1
5. Log out, log in as Hospital Admin
6. View emergencies
   - Admin SHOULD see both Case #1 and any cases from Paramedic B ✅
```

### Real-Time Updates Testing

```
1. Open Emergency Dashboard on web
2. Mobile app creates new emergency
3. Web dashboard immediately shows new case
   - Show alert/notification
4. Mobile app updates case status
5. Web dashboard status updates in real-time ✅
```

---

## 📦 TECH STACK RECOMMENDATIONS

**Frontend**:

- React 18+ with TypeScript
- Firebase SDK 10+
- Tailwind CSS or Material UI
- React Query or SWR (data fetching)
- Google Maps API (for ambulance tracking)

**Build Tools**:

- Vite (fast dev server)
- ESBuild (minification)
- GitHub Actions (CI/CD)

**Deployment**:

- Firebase Hosting (simplest)
- Or: Vercel/Netlify (if using separate backend)

---

## 📊 ESTIMATED EFFORT

| Phase     | Tasks                  | Days           | Dev(s)         |
| --------- | ---------------------- | -------------- | -------------- |
| 1         | Setup & Auth           | 2-3            | 1              |
| 2         | Approval Dashboard     | 3-4            | 1              |
| 3         | Emergency Dashboard    | 4-5            | 2              |
| 4         | User Management        | 2-3            | 1              |
| 5         | Reports                | 2-3            | 1              |
| 6         | Testing & Optimization | 3-4            | 2              |
| **TOTAL** |                        | **16-22 days** | **6-8 people** |

_Assuming 8-hour work days, can be parallelized_

---

## ✅ LAUNCH CHECKLIST

**Frontend**:

- [ ] All pages responsive on mobile/tablet
- [ ] Dark mode support (if needed)
- [ ] Accessibility compliance (WCAG AA)
- [ ] Performance: Lighthouse score >90

**Backend**:

- [ ] Security rules deployed
- [ ] Composite indexes created
- [ ] Cloud Functions deployed (if used)
- [ ] Backup strategy defined

**Testing**:

- [ ] All workflows tested end-to-end
- [ ] Data isolation verified
- [ ] Real-time updates working
- [ ] Load testing passed
- [ ] Security audit completed

**Deployment**:

- [ ] Domain configured
- [ ] SSL certificate valid
- [ ] Error monitoring (Sentry/similar)
- [ ] Uptime monitoring
- [ ] Backup & disaster recovery tested

---

## 🚀 POST-LAUNCH MONITORING

**Key Metrics to Track**:

- Page load time
- Firebase operation latency
- Error rate
- User approval processing time
- Emergency response metrics

**Alerts to Set Up**:

- Firebase quota alerts
- Error rate thresholds
- Performance degradation
- Downtime

---

## 📞 HANDOFF NOTES

**From Mobile Team**:

- Firebase initialization must be BEFORE app renders
- User-scoped queries (assignedTo) are CRITICAL for security
- Real-time listeners needed for status changes
- Timestamps must use server time

**For Web Team**:

- Approval workflow is user-blocking (paramedics cannot work until approved)
- Emergency dashboard is mission-critical (admins depend on real-time updates)
- Data isolation must be verified before production launch
- All composite indexes must be created before load testing

**For DevOps**:

- Set up CI/CD pipeline for web dashboard
- Configure Firebase backup strategy
- Set up error monitoring and alerting
- Implement database archival for old cases (>90 days)

---

**Status**: ✅ READY FOR WEB TEAM IMPLEMENTATION  
**Last Updated**: April 19, 2026
