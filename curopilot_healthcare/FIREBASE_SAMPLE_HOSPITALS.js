// 🔥 SAMPLE HOSPITAL DATA FOR FIREBASE
// Run this in Firebase Console > Firestore > Add Documents

const sampleHospitals = [
  {
    id: "hosp_om",
    name: "Om General Hospital",
    status: "active",
    lat: 28.6139,  // Delhi coordinates
    lng: 77.2090,
    address: "Connaught Place, New Delhi",
    phone: "+91-11-12345678",
    emergency_contact: "+91-11-98765432",
    capacity: 500,
    specialties: ["Emergency", "Cardiology", "Neurology", "Trauma"],
    createdAt: new Date(),
    updatedAt: new Date()
  },
  {
    id: "hosp_city",
    name: "City General Hospital",
    status: "active",
    lat: 40.7128,  // New York coordinates
    lng: -74.0060,
    address: "123 Medical Center Drive, New York, NY",
    phone: "+1-212-555-0123",
    emergency_contact: "+1-212-555-0199",
    capacity: 750,
    specialties: ["Emergency", "Surgery", "Pediatrics", "Oncology"],
    createdAt: new Date(),
    updatedAt: new Date()
  },
  {
    id: "hosp_metro",
    name: "Metro Trauma Center",
    status: "active",
    lat: 19.0760,  // Mumbai coordinates
    lng: 72.8777,
    address: "Bandra West, Mumbai, Maharashtra",
    phone: "+91-22-12345678",
    emergency_contact: "+91-22-98765432",
    capacity: 600,
    specialties: ["Trauma", "Emergency", "Orthopedics", "Neurosurgery"],
    createdAt: new Date(),
    updatedAt: new Date()
  }
];

// Instructions:
// 1. Go to Firebase Console > Firestore Database
// 2. Click "Add collection" if hospitals collection doesn't exist
// 3. Collection ID: hospitals
// 4. Add each hospital as a document with the ID above
// 5. Copy the fields from each object above

console.log("Sample hospitals data ready to import:", sampleHospitals);