# High Level Design (HLD)
## Smart Community Space Management

---

> **Team Name:** Team001  
> **Members:** Anuj Goyal · Vishwajeet Dubey · Arnav Lihantu  
> **Platform:** Flutter (Android & iOS)  
> **Version:** 1.0.0

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [Architecture Overview](#2-architecture-overview)
3. [Component Breakdown](#3-component-breakdown)
4. [Module Design](#4-module-design)
5. [Database Design](#5-database-design)
6. [API Design](#6-api-design)
7. [Real-Time Communication](#7-real-time-communication)
8. [Security Design](#8-security-design)
9. [Data Flow Diagrams](#9-data-flow-diagrams)
10. [Tech Stack Summary](#10-tech-stack-summary)
11. [Non-Functional Requirements](#11-non-functional-requirements)
12. [Future Scope](#12-future-scope)

---

## 1. System Overview

Smart Community Space Management is a cross-platform mobile application that allows housing community residents to discover, check availability, and book shared facilities — such as gyms, community halls, and parking slots — through an intuitive mobile interface.

### Goals
- Provide a centralized platform for space booking within gated communities.
- Eliminate double-bookings and scheduling conflicts with a real-time slot system.
- Offer residents visibility into live occupancy status of shared spaces.
- Send automated notifications on booking events.

### Scope
| In Scope | Out of Scope |
|---|---|
| User registration & login | Admin dashboard (v1) |
| Browse & book shared spaces | Payment gateway (v1) |
| Real-time occupancy updates | IoT sensor integration (v1) |
| Booking history & cancellation | AI usage prediction (v1) |
| Push notifications | Multi-community support (v1) |

---

## 2. Architecture Overview

The application follows a **3-Tier Client-Server Architecture** with a real-time layer.

```
┌──────────────────────────────────────────────────────────────┐
│                        CLIENT LAYER                          │
│              Flutter App (Android / iOS)                     │
│   ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│   │  Screens │  │ Widgets  │  │ Services │  │  Models  │   │
│   └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└───────────────────────┬──────────────────────────────────────┘
                        │ HTTPS / WebSocket
┌───────────────────────▼──────────────────────────────────────┐
│                      API GATEWAY LAYER                       │
│              Node.js + Express.js REST API                   │
│   ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│   │   Auth   │  │  Spaces  │  │Bookings  │  │  Users   │   │
│   │  Router  │  │  Router  │  │  Router  │  │  Router  │   │
│   └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└───────────────────────┬──────────────────────────────────────┘
                        │
┌───────────────────────▼──────────────────────────────────────┐
│                      DATA LAYER                              │
│   ┌──────────────────────┐   ┌──────────────────────────┐   │
│   │     MongoDB           │   │  Firebase / WebSocket    │   │
│   │  (Primary Database)  │   │  (Real-Time Layer)       │   │
│   └──────────────────────┘   └──────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

### Architectural Pattern
- **Client:** Flutter with BLoC / Provider state management
- **Server:** RESTful API using Express.js with MVC pattern
- **Real-Time:** Firebase Realtime Database or WebSockets for live occupancy
- **Notifications:** Firebase Cloud Messaging (FCM)

---

## 3. Component Breakdown

### 3.1 Flutter App (Frontend)

```
lib/
├── main.dart                    # App entry point, theme, routing
├── models/
│   ├── user_model.dart          # User data model
│   ├── space_model.dart         # Community space model
│   ├── booking_model.dart       # Booking data model
│   └── slot_model.dart          # Time slot model
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── spaces/
│   │   ├── spaces_list_screen.dart
│   │   └── space_detail_screen.dart
│   ├── booking/
│   │   ├── booking_screen.dart
│   │   └── booking_history_screen.dart
│   └── notifications/
│       └── notifications_screen.dart
├── widgets/
│   ├── space_card.dart
│   ├── slot_picker.dart
│   ├── booking_tile.dart
│   └── occupancy_indicator.dart
└── services/
    ├── auth_service.dart        # Auth API calls
    ├── space_service.dart       # Spaces API calls
    ├── booking_service.dart     # Booking API calls
    ├── realtime_service.dart    # Firebase / WebSocket listener
    └── notification_service.dart
```

### 3.2 Node.js Backend

```
server/
├── app.js                       # Express app setup
├── config/
│   ├── db.js                    # MongoDB connection
│   └── firebase.js              # Firebase admin SDK
├── models/
│   ├── User.js
│   ├── Space.js
│   └── Booking.js
├── routes/
│   ├── authRoutes.js
│   ├── spaceRoutes.js
│   └── bookingRoutes.js
├── controllers/
│   ├── authController.js
│   ├── spaceController.js
│   └── bookingController.js
├── middleware/
│   ├── authMiddleware.js        # JWT verification
│   └── errorHandler.js
└── utils/
    ├── notificationHelper.js    # FCM push notifications
    └── slotHelper.js            # Slot conflict detection
```

---

## 4. Module Design

### 4.1 Authentication Module

**Responsibilities:** Register, login, JWT token issuance, session management.

```
User → Register/Login Screen
     → AuthService (Flutter)
     → POST /api/auth/register or /api/auth/login
     → authController (Node.js)
     → MongoDB (Users Collection)
     ← JWT Token
     ← Stored in Secure Storage (Flutter)
```

**Token Strategy:**
- Access Token: 1 hour expiry (JWT)
- Refresh Token: 7 days expiry (stored securely)

---

### 4.2 Space Management Module

**Responsibilities:** List all community spaces, view details, check real-time occupancy.

| Space Type | Attributes |
|---|---|
| Gym | Capacity, timings, current occupancy |
| Community Hall | Capacity, amenities, block booking |
| Parking Slot | Slot number, vehicle type, status |
| Swimming Pool | Capacity, age restrictions, timings |

---

### 4.3 Booking Module

**Responsibilities:** Create, view, cancel bookings; enforce slot conflict rules.

**Booking States:**
```
PENDING → CONFIRMED → COMPLETED
                   ↘ CANCELLED
```

**Conflict Detection Logic:**
```
On new booking request:
  1. Fetch all bookings for (space_id, date)
  2. Check if requested slot overlaps any CONFIRMED booking
  3. If conflict → reject with error message
  4. If no conflict → create booking, update occupancy
```

---

### 4.4 Notification Module

**Responsibilities:** Send push notifications via Firebase Cloud Messaging (FCM).

| Trigger | Notification |
|---|---|
| Booking Confirmed | "Your booking for [Space] at [Time] is confirmed!" |
| Booking Cancelled | "Your booking for [Space] has been cancelled." |
| Reminder (1 hr before) | "Reminder: Your slot at [Space] starts in 1 hour." |
| Occupancy Full | "[Space] is currently at full capacity." |

---

## 5. Database Design

### MongoDB Collections

#### Users Collection
```json
{
  "_id": "ObjectId",
  "name": "string",
  "email": "string (unique)",
  "passwordHash": "string",
  "phone": "string",
  "flatNumber": "string",
  "fcmToken": "string",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

#### Spaces Collection
```json
{
  "_id": "ObjectId",
  "name": "string",
  "type": "enum [gym, hall, parking, pool]",
  "description": "string",
  "capacity": "number",
  "location": "string",
  "amenities": ["string"],
  "operatingHours": {
    "open": "string (HH:MM)",
    "close": "string (HH:MM)"
  },
  "slotDurationMinutes": "number",
  "isActive": "boolean",
  "imageUrl": "string"
}
```

#### Bookings Collection
```json
{
  "_id": "ObjectId",
  "userId": "ObjectId (ref: Users)",
  "spaceId": "ObjectId (ref: Spaces)",
  "date": "Date",
  "startTime": "string (HH:MM)",
  "endTime": "string (HH:MM)",
  "status": "enum [pending, confirmed, cancelled, completed]",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

#### Indexes
- `Bookings`: compound index on `(spaceId, date, status)` for fast conflict queries
- `Users`: unique index on `email`
- `Bookings`: index on `userId` for history queries

---

## 6. API Design

### Base URL: `https://api.smartcommunity.app/v1`

### Authentication Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/auth/register` | Register new user |
| POST | `/auth/login` | Login and receive JWT |
| POST | `/auth/logout` | Invalidate refresh token |
| POST | `/auth/refresh` | Get new access token |

### Spaces Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/spaces` | List all spaces |
| GET | `/spaces/:id` | Get space details |
| GET | `/spaces/:id/slots?date=YYYY-MM-DD` | Get available slots for a date |
| GET | `/spaces/:id/occupancy` | Get current occupancy |

### Bookings Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/bookings` | Create a new booking |
| GET | `/bookings/my` | Get current user's bookings |
| GET | `/bookings/:id` | Get single booking detail |
| PATCH | `/bookings/:id/cancel` | Cancel a booking |

### Response Format
```json
{
  "success": true,
  "data": { },
  "message": "string",
  "error": null
}
```

---

## 7. Real-Time Communication

### Strategy: Firebase Realtime Database

Used specifically for live occupancy counters and instant status updates.

```
Booking Created/Cancelled
    → Node.js updates MongoDB
    → Node.js writes to Firebase RTDB path: /spaces/{spaceId}/occupancy
    → Flutter app listens to the Firebase stream
    → UI updates occupancy indicator in real-time
```

### Firebase RTDB Structure
```
/spaces
  /{spaceId}
    /currentOccupancy: number
    /status: "available" | "full" | "closed"
    /lastUpdated: timestamp
```

### Fallback: WebSocket
If Firebase is unavailable, the backend falls back to a WebSocket server using the `ws` npm package, emitting `occupancy_update` events on the same path pattern.

---

## 8. Security Design

| Concern | Approach |
|---|---|
| Authentication | JWT (HS256), 1-hour expiry |
| Password Storage | bcrypt with salt rounds = 12 |
| Token Storage (Flutter) | `flutter_secure_storage` (Keychain/Keystore) |
| API Protection | Bearer token middleware on all protected routes |
| Input Validation | `express-validator` on all POST/PATCH routes |
| HTTPS | All traffic over TLS/SSL |
| Rate Limiting | `express-rate-limit` — 100 requests/15 min per IP |

---

## 9. Data Flow Diagrams

### 9.1 User Registration Flow
```
User fills Register Form
  → Flutter validates input locally
  → AuthService.register(name, email, password, flat)
  → POST /auth/register
  → authController hashes password (bcrypt)
  → Saves User to MongoDB
  → Returns JWT token
  → Flutter stores token in SecureStorage
  → Navigate to Home Screen
```

### 9.2 Booking Creation Flow
```
User selects Space → picks Date → picks Slot
  → BookingService.createBooking(spaceId, date, slot)
  → POST /bookings  [Authorization: Bearer <token>]
  → bookingController checks JWT
  → slotHelper checks for conflicts in MongoDB
  → If conflict: return 409 Conflict
  → If clear:
      → Save Booking (status: confirmed)
      → Update Firebase occupancy counter
      → Trigger FCM notification to user
  → Flutter receives response
  → Show confirmation screen
  → Update booking history
```

### 9.3 Real-Time Occupancy Flow
```
User opens Space Detail Screen
  → realtime_service.dart subscribes to Firebase path
  → /spaces/{spaceId}/currentOccupancy
  → OccupancyIndicator widget rebuilds on each stream event
  → [When another user books]
  → Backend writes new occupancy to Firebase
  → Stream fires → UI updates automatically
```

---

## 10. Tech Stack Summary

| Layer | Technology | Purpose |
|---|---|---|
| Mobile Frontend | Flutter (Dart) | Cross-platform UI |
| State Management | Provider / BLoC | App state |
| Secure Storage | flutter_secure_storage | JWT token storage |
| HTTP Client | Dio | REST API calls |
| Backend Runtime | Node.js | Server-side logic |
| Web Framework | Express.js | REST API routing |
| Database | MongoDB (Atlas) | Persistent data store |
| ODM | Mongoose | MongoDB modeling |
| Real-Time | Firebase RTDB | Live occupancy updates |
| Push Notifications | Firebase FCM | Booking alerts |
| Auth | JWT + bcrypt | Secure authentication |
| Deployment | Railway / Render | Backend hosting |

---

## 11. Non-Functional Requirements

| NFR | Target |
|---|---|
| API Response Time | < 500ms (p95) |
| App Launch Time | < 2 seconds (cold start) |
| Real-Time Update Latency | < 1 second |
| Concurrent Users | Up to 200 (v1) |
| Uptime | 99.5% (v1 target) |
| Data Backup | Daily MongoDB Atlas snapshots |
| Platform Support | Android 8.0+ / iOS 13+ |

---

## 12. Future Scope

| Feature | Description |
|---|---|
| Admin Dashboard | Web portal for facility managers to manage spaces and bookings |
| Payment Integration | Razorpay / Stripe for paid facility bookings |
| AI Usage Prediction | ML model to predict peak hours and suggest optimal slots |
| IoT Occupancy Tracking | Sensor-based real-time headcount without manual check-in |
| Multi-Community Support | Onboard multiple housing societies on the same platform |
| Rating & Reviews | Residents can rate facilities after use |
| Waitlist System | Auto-notify users when a full slot becomes available |

---

*Document prepared by Team001 — Anuj Goyal, Vishwajeet Dubey, Arnav Lihantu*