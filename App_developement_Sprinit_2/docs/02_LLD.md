# CommunitySpace — Low Level Design (LLD)

## 1. Folder Structure

```
communityspace/
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_strings.dart
│   │   │   └── firestore_keys.dart
│   │   ├── router/
│   │   │   └── app_router.dart
│   │   └── utils/
│   │       ├── date_utils.dart
│   │       └── validators.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── space_model.dart
│   │   │   ├── booking_model.dart
│   │   │   ├── user_model.dart
│   │   │   └── checkin_model.dart
│   │   └── repositories/
│   │       ├── space_repository.dart
│   │       ├── booking_repository.dart
│   │       └── auth_repository.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── space_provider.dart
│   │   └── booking_provider.dart
│   └── ui/
│       ├── screens/
│       │   ├── splash_screen.dart
│       │   ├── auth/
│       │   │   ├── login_screen.dart
│       │   │   └── register_screen.dart
│       │   ├── home/
│       │   │   └── home_screen.dart
│       │   ├── space_detail/
│       │   │   └── space_detail_screen.dart
│       │   ├── booking/
│       │   │   ├── booking_screen.dart
│       │   │   └── my_bookings_screen.dart
│       │   ├── checkin/
│       │   │   └── checkin_screen.dart
│       │   └── admin/
│       │       ├── admin_dashboard.dart
│       │       ├── manage_spaces_screen.dart
│       │       └── add_edit_space_screen.dart
│       └── widgets/
│           ├── occupancy_bar.dart
│           ├── status_badge.dart
│           └── time_slot_picker.dart
├── pubspec.yaml
└── README.md
```

---

## 2. Data Models

### 2.1 SpaceModel

```dart
class SpaceModel {
  final String id;
  final String name;
  final String type;           // gym | hall | parking | pool | clubhouse
  final String description;
  final String imageUrl;
  final int maxCapacity;
  int currentOccupancy;        // mutable for real-time updates
  final bool isOpen;
  final String openTime;       // "06:00"
  final String closeTime;      // "22:00"
  final int floorNumber;
  final List<String> rules;
  final List<String> amenities;
  final bool bookingRequired;
  final int slotDurationMinutes;
  final Timestamp createdAt;

  // Computed properties
  double get occupancyPercent => currentOccupancy / maxCapacity;
  bool get isFull => currentOccupancy >= maxCapacity;

  OccupancyStatus get status {
    if (!isOpen) return OccupancyStatus.closed;
    if (isFull) return OccupancyStatus.full;
    if (occupancyPercent > 0.8) return OccupancyStatus.crowded;
    if (occupancyPercent > 0.5) return OccupancyStatus.moderate;
    return OccupancyStatus.available;
  }

  factory SpaceModel.fromFirestore(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toMap() { ... }
}

enum OccupancyStatus { available, moderate, crowded, full, closed }
```

### 2.2 BookingModel

```dart
class BookingModel {
  final String id;
  final String spaceId;
  final String spaceName;
  final String userId;
  final String userName;
  final String userFlat;
  final DateTime startTime;
  final DateTime endTime;
  BookingStatus status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Timestamp createdAt;

  bool get isActive => status == BookingStatus.confirmed
      && DateTime.now().isAfter(startTime)
      && DateTime.now().isBefore(endTime);

  bool get canCancel => startTime.difference(DateTime.now()).inHours >= 2;

  factory BookingModel.fromFirestore(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toMap() { ... }
}

enum BookingStatus { confirmed, cancelled, completed, noShow }
```

### 2.3 UserModel

```dart
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String flatNumber;
  final String tower;
  final UserRole role;
  final String? fcmToken;
  final Timestamp createdAt;

  bool get isAdmin => role == UserRole.admin;

  factory UserModel.fromFirestore(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toMap() { ... }
}

enum UserRole { resident, admin, security }
```

### 2.4 CheckinModel

```dart
class CheckinModel {
  final String id;
  final String userId;
  final String userName;
  final String flatNumber;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String? bookingId;

  bool get isCheckedOut => checkOutTime != null;

  factory CheckinModel.fromFirestore(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toMap() { ... }
}
```

---

## 3. Firestore Schema

```
Firestore Root
│
├── users/
│   └── {uid}/
│       ├── name: string
│       ├── email: string
│       ├── flatNumber: string
│       ├── tower: string
│       ├── role: "resident" | "admin" | "security"
│       └── fcmToken: string
│
├── spaces/
│   └── {spaceId}/
│       ├── name: string
│       ├── type: string
│       ├── maxCapacity: number
│       ├── currentOccupancy: number   ← updated via transactions
│       ├── isOpen: boolean
│       ├── openTime: string
│       ├── closeTime: string
│       ├── bookingRequired: boolean
│       ├── slotDurationMinutes: number
│       └── checkins/              ← subcollection
│           └── {checkinId}/
│               ├── userId: string
│               ├── checkInTime: timestamp
│               └── checkOutTime: timestamp?
│
├── bookings/
│   └── {bookingId}/
│       ├── spaceId: string
│       ├── userId: string
│       ├── startTime: timestamp
│       ├── endTime: timestamp
│       ├── status: string
│       ├── checkInTime: timestamp?
│       └── checkOutTime: timestamp?
│
└── notifications/
    └── {notifId}/
        ├── userId: string
        ├── title: string
        ├── body: string
        ├── type: string
        ├── read: boolean
        └── createdAt: timestamp
```

---

## 4. Repository Layer

### 4.1 SpaceRepository

```dart
class SpaceRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Real-time stream of all spaces
  Stream<List<SpaceModel>> getSpacesStream() {
    return _db.collection('spaces')
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(SpaceModel.fromFirestore).toList());
  }

  // Get single space
  Future<SpaceModel?> getSpace(String spaceId) async { ... }

  // Create space (admin only)
  Future<void> addSpace(SpaceModel space) async { ... }

  // Update space (admin only)
  Future<void> updateSpace(String spaceId, Map<String, dynamic> data) async { ... }

  // Delete space (admin only)
  Future<void> deleteSpace(String spaceId) async { ... }

  // Check in — increment with transaction
  Future<bool> checkIn(String spaceId, CheckinModel checkin) async {
    return _db.runTransaction((tx) async {
      final ref = _db.collection('spaces').doc(spaceId);
      final snap = await tx.get(ref);
      final current = snap['currentOccupancy'] as int;
      final max = snap['maxCapacity'] as int;
      if (current >= max) return false;
      tx.update(ref, {'currentOccupancy': current + 1});
      tx.set(ref.collection('checkins').doc(), checkin.toMap());
      return true;
    });
  }

  // Check out — decrement with transaction
  Future<void> checkOut(String spaceId, String checkinId) async {
    return _db.runTransaction((tx) async {
      final ref = _db.collection('spaces').doc(spaceId);
      final snap = await tx.get(ref);
      final current = snap['currentOccupancy'] as int;
      tx.update(ref, {'currentOccupancy': max(0, current - 1)});
      tx.update(ref.collection('checkins').doc(checkinId),
          {'checkOutTime': FieldValue.serverTimestamp()});
    });
  }
}
```

### 4.2 BookingRepository

```dart
class BookingRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get user's bookings stream
  Stream<List<BookingModel>> getUserBookingsStream(String userId) {
    return _db.collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());
  }

  // Get bookings for a space on a given date
  Future<List<BookingModel>> getSpaceBookingsForDate(
      String spaceId, DateTime date) async { ... }

  // Check slot availability
  Future<bool> isSlotAvailable(
      String spaceId, DateTime start, DateTime end) async {
    final query = await _db.collection('bookings')
        .where('spaceId', isEqualTo: spaceId)
        .where('status', isEqualTo: 'confirmed')
        .where('startTime', isLessThan: Timestamp.fromDate(end))
        .where('endTime', isGreaterThan: Timestamp.fromDate(start))
        .get();
    return query.docs.isEmpty;
  }

  // Create booking
  Future<String> createBooking(BookingModel booking) async { ... }

  // Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp()
    });
  }
}
```

### 4.3 AuthRepository

```dart
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String flatNumber,
    required String tower,
    required String phone,
  }) async { ... }

  Future<UserModel> signIn(String email, String password) async { ... }

  Future<void> signOut() async => _auth.signOut();

  Future<UserModel?> getCurrentUser() async { ... }

  Future<void> updateFcmToken(String uid, String token) async { ... }
}
```

---

## 5. Provider Layer

### 5.1 SpaceProvider

```dart
class SpaceProvider extends ChangeNotifier {
  final SpaceRepository _repo;
  List<SpaceModel> _spaces = [];
  bool _loading = true;
  String? _error;
  StreamSubscription? _sub;

  List<SpaceModel> get spaces => _spaces;
  bool get loading => _loading;
  String? get error => _error;

  // Filter by type
  List<SpaceModel> byType(String type) =>
      _spaces.where((s) => s.type == type).toList();

  void startListening() {
    _sub = _repo.getSpacesStream().listen(
      (spaces) { _spaces = spaces; _loading = false; notifyListeners(); },
      onError: (e) { _error = e.toString(); notifyListeners(); }
    );
  }

  Future<bool> checkIn(String spaceId, CheckinModel checkin) async { ... }
  Future<void> checkOut(String spaceId, String checkinId) async { ... }
  Future<void> addSpace(SpaceModel space) async { ... }
  Future<void> updateSpace(String id, Map<String, dynamic> data) async { ... }
  Future<void> deleteSpace(String id) async { ... }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }
}
```

### 5.2 BookingProvider

```dart
class BookingProvider extends ChangeNotifier {
  final BookingRepository _repo;
  List<BookingModel> _myBookings = [];
  List<DateTime> _unavailableSlots = [];

  List<BookingModel> get upcoming =>
      _myBookings.where((b) => b.startTime.isAfter(DateTime.now())
          && b.status == BookingStatus.confirmed).toList();

  List<BookingModel> get past =>
      _myBookings.where((b) => b.startTime.isBefore(DateTime.now())).toList();

  Future<void> loadMyBookings(String userId) async { ... }

  Future<void> loadAvailableSlots(
      String spaceId, DateTime date, int slotMinutes) async { ... }

  Future<String?> createBooking(BookingModel booking) async { ... }

  Future<void> cancelBooking(String bookingId) async { ... }
}
```

---

## 6. Router Design

```dart
// app_router.dart
final router = GoRouter(
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final isLoggedIn = auth.currentUser != null;
    if (!isLoggedIn && !state.matchedLocation.startsWith('/auth')) {
      return '/auth/login';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/splash',         builder: (_, __) => SplashScreen()),
    GoRoute(path: '/auth/login',     builder: (_, __) => LoginScreen()),
    GoRoute(path: '/auth/register',  builder: (_, __) => RegisterScreen()),
    GoRoute(path: '/home',           builder: (_, __) => HomeScreen()),
    GoRoute(path: '/space/:id',      builder: (_, state) =>
        SpaceDetailScreen(spaceId: state.pathParameters['id']!)),
    GoRoute(path: '/booking/:id',    builder: (_, state) =>
        BookingScreen(spaceId: state.pathParameters['id']!)),
    GoRoute(path: '/my-bookings',    builder: (_, __) => MyBookingsScreen()),
    GoRoute(path: '/checkin/:id',    builder: (_, state) =>
        CheckinScreen(spaceId: state.pathParameters['id']!)),
    GoRoute(path: '/admin',          builder: (_, __) => AdminDashboard(),
      redirect: (ctx, _) => ctx.read<AuthProvider>().currentUser?.isAdmin == true
          ? null : '/home'),
  ],
);
```

---

## 7. Key Widget Designs

### OccupancyBar Widget

```dart
class OccupancyBar extends StatelessWidget {
  final int current;
  final int max;

  Color get _barColor {
    final pct = current / max;
    if (pct > 0.8) return Colors.red;
    if (pct > 0.5) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$current / $max people',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text('${((current / max) * 100).round()}%',
                style: TextStyle(fontWeight: FontWeight.bold, color: _barColor)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: current / max,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(_barColor),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
```

### TimeSlotPicker Widget

```dart
class TimeSlotPicker extends StatefulWidget {
  final List<DateTime> availableSlots;
  final List<DateTime> bookedSlots;
  final Function(DateTime) onSelected;
  ...
}
// Renders a GridView of time buttons
// Greyed out + disabled for bookedSlots
// Teal/green for availableSlots
// Blue border for selected slot
```

---

## 8. Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isAuth() {
      return request.auth != null;
    }

    function isAdmin() {
      return isAuth() &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    function isOwner(userId) {
      return isAuth() && request.auth.uid == userId;
    }

    // Users collection
    match /users/{userId} {
      allow read: if isOwner(userId) || isAdmin();
      allow write: if isOwner(userId);
    }

    // Spaces collection — anyone authenticated can read
    match /spaces/{spaceId} {
      allow read: if isAuth();
      allow create, update, delete: if isAdmin();

      // Checkins subcollection
      match /checkins/{checkinId} {
        allow read: if isAuth();
        allow create: if isAuth();
        allow update: if isOwner(resource.data.userId) || isAdmin();
      }
    }

    // Bookings — users can only see/manage their own
    match /bookings/{bookingId} {
      allow read: if isOwner(resource.data.userId) || isAdmin();
      allow create: if isAuth() && isOwner(request.resource.data.userId);
      allow update: if isOwner(resource.data.userId) || isAdmin();
      allow delete: if isAdmin();
    }

    // Notifications
    match /notifications/{notifId} {
      allow read, update: if isOwner(resource.data.userId);
      allow create: if isAuth();
    }
  }
}
```

---

## 9. FCM Notification Implementation

```dart
// In main.dart — Firebase Messaging setup
Future<void> initNotifications() async {
  final messaging = FirebaseMessaging.instance;

  await messaging.requestPermission(alert: true, badge: true, sound: true);

  final token = await messaging.getToken();
  if (token != null) {
    await AuthRepository().updateFcmToken(
      FirebaseAuth.instance.currentUser!.uid, token);
  }

  // Foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
    FlutterLocalNotificationsPlugin().show(
      0,
      msg.notification?.title,
      msg.notification?.body,
      const NotificationDetails(
        android: AndroidNotificationDetails('bookings', 'Booking Alerts'),
      ),
    );
  });

  // Background tap
  FirebaseMessaging.onMessageOpenedApp.listen((msg) {
    // Navigate to relevant screen based on msg.data
  });
}
```

---

## 10. Error Handling Strategy

| Layer       | Strategy                                                              |
|-------------|-----------------------------------------------------------------------|
| Repository  | Catch FirebaseException, throw typed AppException                     |
| Provider    | Set `_error` string, call `notifyListeners()`                         |
| UI          | Show SnackBar for transient errors, error widget for screen-level     |
| Network     | Firestore offline persistence handles connectivity drops automatically |

```dart
// Typed exceptions
class AppException implements Exception {
  final String message;
  final String code;
  const AppException({required this.message, required this.code});
}

// Usage in repository
try {
  await _db.collection('spaces').doc(id).update(data);
} on FirebaseException catch (e) {
  throw AppException(message: e.message ?? 'Update failed', code: e.code);
}
```

---

## 11. Performance Optimizations

- Use `StreamBuilder` with `.snapshots()` only for screens that need real-time data
- Use `FutureBuilder` for one-time loads (booking history)
- Paginate bookings history with `startAfterDocument`
- Cache space images with `CachedNetworkImage`
- Use `const` constructors everywhere possible
- Debounce search/filter inputs
- Dispose stream subscriptions in `dispose()` of every Provider
