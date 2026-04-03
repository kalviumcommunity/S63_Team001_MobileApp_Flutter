# CommunitySpace — System Design

## 1. System Context

CommunitySpace is a real-time occupancy and booking management system for housing communities. It serves residents who need visibility into shared space availability, and admins who manage those spaces.

```
                 ┌──────────────────────────────────────────────┐
                 │              COMMUNITYSPACE SYSTEM            │
                 │                                              │
 ┌──────────┐    │   ┌──────────────┐    ┌──────────────────┐  │
 │ Resident │───►│   │ Flutter App  │    │ Firebase Backend │  │    ┌──────────┐
 │ (Mobile) │    │   │  (Android /  │◄──►│  Firestore       │  │───►│  Admin   │
 └──────────┘    │   │    iOS)      │    │  Auth / FCM      │  │    │ (Mobile) │
                 │   └──────────────┘    └──────────────────┘  │    └──────────┘
                 │                                              │
                 └──────────────────────────────────────────────┘
```

---

## 2. Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        FLUTTER APPLICATION                              │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      PRESENTATION LAYER                         │   │
│  │  HomeScreen  SpaceDetail  BookingScreen  CheckIn  AdminPanel    │   │
│  └─────────────────────────┬───────────────────────────────────────┘   │
│                            │ reads / notifies                          │
│  ┌─────────────────────────▼───────────────────────────────────────┐   │
│  │                      PROVIDER LAYER                             │   │
│  │     AuthProvider   SpaceProvider   BookingProvider              │   │
│  └─────────────────────────┬───────────────────────────────────────┘   │
│                            │ calls                                     │
│  ┌─────────────────────────▼───────────────────────────────────────┐   │
│  │                    REPOSITORY LAYER                             │   │
│  │   AuthRepository  SpaceRepository  BookingRepository            │   │
│  └─────────────────────────┬───────────────────────────────────────┘   │
│                            │                                           │
└────────────────────────────┼────────────────────────────────────────── ┘
                             │ Firebase SDK
┌────────────────────────────▼────────────────────────────────────────────┐
│                         FIREBASE PLATFORM                               │
│                                                                         │
│   ┌─────────────┐  ┌─────────────┐  ┌───────────────┐  ┌───────────┐  │
│   │  Firestore  │  │ Firebase    │  │  Firebase     │  │ Firebase  │  │
│   │  (Database) │  │   Auth      │  │  Cloud        │  │ Storage   │  │
│   │             │  │             │  │  Messaging    │  │ (Images)  │  │
│   └─────────────┘  └─────────────┘  └───────────────┘  └───────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Real-Time Data Architecture

### 3.1 Why Firestore for Real-Time?

Firestore uses persistent WebSocket connections (`onSnapshot` listeners). When any document changes in Firestore, all active listeners across all devices receive the update within ~1 second. This is ideal for occupancy tracking where hundreds of residents may look at the same space simultaneously.

```
Device A                 Firestore              Device B (100 users)
   │                        │                        │
   │  checkIn() ────────────►│                        │
   │  Transaction:           │  onSnapshot fires ────►│
   │  occupancy: 5 → 6       │                   ────►│
   │                         │                   ────►│ (all 100 see "6" within ~1s)
```

### 3.2 Occupancy Update Flow (Transaction-Safe)

```dart
// Race condition scenario WITHOUT transaction:
// User A reads occupancy=9, User B reads occupancy=9
// Both write 10, both succeed → actual count is 10 but 2 people entered
// Result: OVERCROWDING

// CORRECT approach — Firestore Transaction:
FirebaseFirestore.instance.runTransaction((transaction) async {
  final docRef = db.collection('spaces').doc(spaceId);
  final snapshot = await transaction.get(docRef);

  final current = snapshot['currentOccupancy'] as int;
  final max     = snapshot['maxCapacity']      as int;

  if (current >= max) {
    throw Exception('Space is full'); // Transaction aborts, no write
  }

  transaction.update(docRef, {
    'currentOccupancy': current + 1,
  });
});
// If two users run this simultaneously, Firestore serializes them
// One will succeed first, the second will re-read the updated value
```

---

## 4. Booking Conflict Prevention

### 4.1 Slot Conflict Query

```
New booking request: Space X, 10:00 – 11:00

Query existing bookings where:
  spaceId == X
  AND status == "confirmed"
  AND startTime < 11:00     (starts before new booking ends)
  AND endTime > 10:00       (ends after new booking starts)

If result is non-empty → CONFLICT → reject
```

### 4.2 Conflict Detection Diagram

```
Timeline for Space X:
──────────────────────────────────────────────────────────
09:00    10:00    11:00    12:00    13:00
  │        │        │        │        │
  └─[A: 9-10]┘
           └──[B: 10-11]──┘
                    └──[C: 11-12]──┘
                             └──[D: 12-13]──┘

New request: 10:30 – 11:30
  → Overlaps with B (ends 11:00 > 10:30) ✗
  → Overlaps with C (starts 11:00 < 11:30) ✗
  → REJECTED
```

---

## 5. Notification System Design

```
┌─────────────────────────────────────────────────────────────┐
│                  NOTIFICATION TRIGGERS                      │
│                                                             │
│  Booking Confirmed    Booking Reminder    Space Available   │
│        │                    │                   │           │
│        └────────────────────┼───────────────────┘           │
│                             │                               │
│                    FCM Cloud Messaging                      │
│                             │                               │
│              ┌──────────────▼──────────────┐                │
│              │   App Foreground?            │                │
│              │  YES → Local Notification   │                │
│              │  NO  → System Notification  │                │
│              └─────────────────────────────┘                │
└─────────────────────────────────────────────────────────────┘
```

### 5.1 Notification Types

| Type              | Trigger                              | Target User    |
|-------------------|--------------------------------------|----------------|
| Booking Confirmed | User completes a booking             | Booking user   |
| Booking Reminder  | 30 min before slot starts            | Booking user   |
| Space Available   | Occupancy drops below 80%            | Interested users |
| Booking Cancelled | Admin cancels a booking              | Booking user   |
| Capacity Warning  | Occupancy exceeds 90%                | Admin          |

---

## 6. Authentication Flow

```
App Launch
    │
    ▼
Firebase Auth — Check current user
    │
    ├── Logged In ──► Fetch user doc from Firestore ──► Load Home
    │
    └── Not Logged ──► Show Login Screen
                           │
                    ┌──────┴──────┐
                    │             │
               Sign In        Register
                    │             │
               Firebase       Create Auth
               Auth.signIn    + Firestore user doc
                    │             │
                    └──────┬──────┘
                           │
                    Load user role
                           │
                    ┌──────┴──────┐
                    │             │
                 Resident       Admin
                    │             │
               Home Screen   Admin Dashboard
```

---

## 7. State Management Flow

```
User taps "Check In"
         │
         ▼
CheckinScreen.onPressed()
         │
         ▼
SpaceProvider.checkIn(spaceId, checkinModel)
         │
         ▼
SpaceRepository.checkIn()
    → Firestore Transaction
         │
    Success? ──NO──► SpaceProvider._error = "Space full"
         │                    │
        YES              UI shows SnackBar "Space is full"
         │
         ▼
Firestore updates document
         │
         ▼
onSnapshot fires on ALL listeners
         │
         ▼
SpaceProvider._spaces updated
         │
         ▼
notifyListeners()
         │
         ▼
All widgets rebuild with new occupancy count
```

---

## 8. Scalability Considerations

### 8.1 Firestore Limits & Handling

| Limit                    | Firestore Default     | Our Handling                          |
|--------------------------|----------------------|---------------------------------------|
| Writes per document/sec  | 1 write/sec per doc  | Use transactions; queue if needed     |
| Read cost                | Per document read    | Use snapshots (1 read for all updates)|
| Query limits             | 1MB response max     | Paginate booking history              |
| Indexes                  | Composite needed     | Add composite for booking queries     |

### 8.2 Required Composite Indexes

```
Collection: bookings
Composite Index 1: spaceId ASC, startTime ASC, status ASC
Composite Index 2: userId ASC, startTime DESC
Composite Index 3: spaceId ASC, status ASC, startTime ASC, endTime ASC
```

### 8.3 Community Size Estimates

| Community Size | Spaces | Daily Bookings | Concurrent Users | Feasibility      |
|---------------|--------|----------------|------------------|------------------|
| Small (< 200 units)  | 5–10   | 50–100         | 20–30    | ✅ Firebase Free tier |
| Medium (200–500)     | 10–20  | 200–400        | 50–100   | ✅ Firebase Blaze pay-as-you-go |
| Large (500–2000)     | 20–50  | 500–2000       | 100–300  | ✅ Blaze with budget alerts |
| Very Large (2000+)   | 50+    | 2000+          | 300+     | ⚠️ Consider backend + Cloud Functions |

---

## 9. Offline Behavior

Firestore SDK has built-in offline persistence enabled by default in Flutter:

```dart
// Already enabled by default, but can configure cache size:
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

| Scenario                       | Behavior                                                 |
|-------------------------------|----------------------------------------------------------|
| User goes offline              | App reads from local cache; shows last known occupancy   |
| User creates booking offline   | Queued locally; syncs when online                        |
| User checks in offline         | Transaction fails gracefully; shows "No connection" msg  |
| App comes back online          | Firestore reconciles local writes with server            |

---

## 10. Firebase Project Setup Checklist

```
□ Create Firebase project at console.firebase.google.com
□ Add Android app (package name: com.yourcompany.communityspace)
□ Add iOS app (bundle ID: com.yourcompany.communityspace)
□ Download google-services.json → place in android/app/
□ Download GoogleService-Info.plist → place in ios/Runner/
□ Enable Authentication → Email/Password provider
□ Enable Cloud Firestore → Start in test mode → then add security rules
□ Enable Firebase Storage (for space images)
□ Enable Cloud Messaging → Note server key for FCM
□ Enable Analytics (auto with FlutterFire)
□ Add composite indexes (see Section 8.2)
□ Set Firestore Security Rules (see LLD Section 8)
□ Set Storage Rules
□ Configure budget alerts on Blaze plan
```

---

## 11. CI/CD & Deployment (Future)

```
Developer pushes code
       │
       ▼
GitHub Actions / Codemagic
       │
  ┌────┴────┐
  │         │
Android    iOS
Build      Build
  │         │
  ▼         ▼
Firebase   TestFlight
App        (beta)
Distribution
(testers)
  │
  ▼
Google Play / App Store
(production)
```

---

## 12. Summary: Technology Stack

| Layer              | Technology                    | Purpose                           |
|--------------------|-------------------------------|-----------------------------------|
| Mobile Framework   | Flutter (Dart)                | Cross-platform UI                 |
| State Management   | Provider                      | Reactive UI updates               |
| Navigation         | go_router                     | Declarative routing               |
| Database           | Cloud Firestore               | Real-time NoSQL database          |
| Authentication     | Firebase Auth                 | User identity management          |
| Push Notifications | Firebase Cloud Messaging      | Booking alerts and reminders      |
| File Storage       | Firebase Storage              | Space images                      |
| Analytics          | Firebase Analytics            | Usage insights for admins         |
| Charts             | fl_chart                      | Occupancy visualization           |
| Caching            | cached_network_image          | Efficient image loading           |
| Local Notifications| flutter_local_notifications   | Foreground notification display   |
