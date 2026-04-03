# CommunitySpace — High Level Design (HLD)

## 1. Problem Statement

Residents in large housing communities have no visibility into the real-time availability of shared spaces like gyms, halls, or parking areas. This causes overcrowding, wasted trips, double bookings, and general inefficiency. The goal is to build a transparent, real-time occupancy and booking platform accessible via mobile.

---

## 2. System Overview

CommunitySpace is a Flutter mobile application backed by Firebase. It enables residents to view live occupancy, book slots in advance, and check in/out of shared spaces. Admins can manage spaces and monitor usage. All data is synchronized in real-time across all connected clients.

```
┌─────────────────────────────────────────────────────────────────┐
│                        MOBILE APP (Flutter)                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────┐   │
│  │ Resident │  │  Booking │  │ Check-in │  │ Admin Panel  │   │
│  │   View   │  │  System  │  │ /out     │  │              │   │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └──────┬───────┘   │
└───────┼─────────────┼─────────────┼────────────────┼───────────┘
        │             │             │                │
        └─────────────┴──────┬──────┴────────────────┘
                             │
        ┌────────────────────▼────────────────────────┐
        │              FIREBASE PLATFORM               │
        │                                             │
        │  ┌──────────────┐   ┌─────────────────────┐ │
        │  │  Firestore   │   │   Firebase Auth      │ │
        │  │  (Real-time  │   │  (Email / Phone OTP) │ │
        │  │   Database)  │   └─────────────────────┘ │
        │  └──────────────┘                           │
        │  ┌──────────────┐   ┌─────────────────────┐ │
        │  │  FCM Push    │   │  Firebase Storage    │ │
        │  │ Notifications│   │  (Space Images)      │ │
        │  └──────────────┘   └─────────────────────┘ │
        │  ┌──────────────┐                           │
        │  │  Analytics   │                           │
        │  └──────────────┘                           │
        └─────────────────────────────────────────────┘
```

---

## 3. Key Stakeholders

| Role      | Description                                                    |
|-----------|----------------------------------------------------------------|
| Resident  | Books spaces, checks in/out, views live occupancy              |
| Admin     | Manages spaces, monitors occupancy, views all bookings         |
| Security  | Can check in/out residents at entry points (future scope)      |

---

## 4. High-Level Architecture

### 4.1 Architecture Pattern
**MVVM with Repository Pattern**
- **View** → Flutter Screens and Widgets
- **ViewModel** → Provider classes (AuthProvider, SpaceProvider, BookingProvider)
- **Repository** → Abstraction layer over Firestore
- **Model** → Dart data classes

### 4.2 Component Architecture

```
┌─────────────────────────────────────────────────┐
│                  Flutter App                    │
│                                                 │
│  UI Layer (Screens & Widgets)                   │
│       │                                         │
│  Provider Layer (State Management)              │
│       │                                         │
│  Repository Layer (Data Abstraction)            │
│       │                                         │
│  Firebase SDK (Firestore / Auth / FCM)          │
└─────────────────────────────────────────────────┘
```

### 4.3 Navigation Architecture
- `go_router` for declarative routing
- Route guards based on auth state and user role
- Deep linking support for booking confirmations

---

## 5. Core Modules

### Module 1: Authentication
- Email/password sign-up and login via Firebase Auth
- Phone OTP verification (optional step)
- Resident profile creation on first login (flat number, tower)
- Role assignment: resident (default) or admin (set in Firestore)

### Module 2: Space Discovery
- Real-time list of all community spaces
- Live occupancy percentage with color-coded indicators
- Filter by space type (gym, hall, parking, pool)
- Open/Closed status based on operating hours

### Module 3: Booking System
- Date and time slot selection
- Conflict detection (no double bookings for same slot)
- Booking confirmation with push notification
- Cancellation with 2-hour advance notice policy

### Module 4: Check-In / Check-Out
- Residents tap Check In on arrival → occupancy counter increments
- Check Out on leaving → counter decrements
- Optional QR-code based check-in (future scope)
- Firestore transactions prevent race conditions

### Module 5: Admin Panel
- Add, edit, delete spaces
- Toggle space open/closed manually
- View all bookings for any space
- Occupancy analytics with charts

### Module 6: Notifications
- Booking confirmation alerts (FCM)
- Reminder 30 minutes before booking starts
- Space availability alerts for favorited spaces
- Overcapacity warnings to admin

---

## 6. Data Flow

### Real-Time Occupancy Flow
```
Resident Check-In
       │
       ▼
App calls SpaceRepository.checkIn(spaceId, userId)
       │
       ▼
Firestore Transaction: currentOccupancy += 1
       │
       ▼
Firestore triggers onSnapshot listeners on all clients
       │
       ▼
All connected residents see updated occupancy instantly
```

### Booking Flow
```
Resident selects slot
       │
       ▼
BookingRepository checks for conflicts (query existing bookings)
       │
  Slot Available?
  ├── YES → Create booking document → Send FCM → Show confirmation
  └── NO  → Show "Slot Unavailable" with next available slot
```

---

## 7. Non-Functional Requirements

| Requirement     | Target                                                        |
|-----------------|---------------------------------------------------------------|
| Latency         | Real-time updates within 1–2 seconds via Firestore listeners  |
| Availability    | Firebase SLA: 99.95% uptime                                   |
| Scalability     | Firestore scales horizontally; handles 1000+ concurrent users |
| Offline Support | Firestore offline persistence enabled by default              |
| Security        | Firestore Security Rules restrict data by role                |
| Performance     | App launch < 2 seconds; smooth 60fps animations               |

---

## 8. Firestore Security Rules (Summary)

```
- All users must be authenticated to read/write
- Users can only read/write their own booking documents
- Space documents: readable by all, writable only by admin role
- Users collection: user can read/write own doc, admin can read all
- Admin role is verified server-side via custom claims or Firestore role field
```

---

## 9. Technology Choices & Justification

| Choice              | Reason                                                                 |
|---------------------|------------------------------------------------------------------------|
| Flutter             | Single codebase for Android + iOS; rich UI; excellent Firebase support |
| Firestore           | Real-time listeners; offline support; serverless; scalable             |
| Firebase Auth       | Turnkey auth with email, phone, Google sign-in options                 |
| Provider            | Lightweight, well-tested Flutter state management                      |
| go_router           | Declarative routing with deep link and guard support                   |
| FCM                 | Free, reliable push notifications integrated with Firebase             |
| fl_chart            | Best-in-class Flutter chart library for occupancy analytics            |

---

## 10. Future Scope

- QR code-based entry/exit scanning
- IoT sensor integration for automatic occupancy detection
- Penalty system for no-shows
- Guest pass system
- Web dashboard for society managers
- Payment gateway for paid bookings (banquet hall)
- WhatsApp bot notifications
