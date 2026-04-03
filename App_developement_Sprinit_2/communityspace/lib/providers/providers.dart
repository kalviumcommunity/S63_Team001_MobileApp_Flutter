import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthRepository authRepo}) : _repo = authRepo {
    // Subscribe immediately so redirect logic works from the start.
    _sub = _repo.authStateChanges.listen((firebaseUser) async {
      await _syncFromFirebaseUser(firebaseUser);
    });
  }

  final AuthRepository _repo;
  StreamSubscription<User?>? _sub;

  UserModel? _currentUser;
  bool _loading = true;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> _syncFromFirebaseUser(User? firebaseUser) async {
    try {
      _loading = true;
      _error = null;
      if (firebaseUser == null) {
        _currentUser = null;
      } else {
        _currentUser = await _repo.getCurrentUserModel();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Email/password signup.
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String flatNumber,
    required String tower,
    required String phone,
  }) async {
    try {
      _error = null;
      _loading = true;
      notifyListeners();
      _currentUser = await _repo.signUp(
        email: email,
        password: password,
        name: name,
        flatNumber: flatNumber,
        tower: tower,
        phone: phone,
      );
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Email/password login.
  Future<void> signIn(String email, String password) async {
    try {
      _error = null;
      _loading = true;
      notifyListeners();
      _currentUser = await _repo.signIn(email, password);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
  }

  /// Syncs FCM token into `users/{uid}.fcmToken` so server messages
  /// can target the right device.
  Future<void> syncFcmToken(String token) async {
    final uid = _currentUser?.uid;
    if (uid == null) return;
    await _repo.updateFcmToken(uid, token);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class SpaceProvider extends ChangeNotifier {
  SpaceProvider({required SpaceRepository spaceRepo})
      : _repo = spaceRepo,
        _spaces = [] {
    // No auto-listening; call startListening explicitly.
  }

  final SpaceRepository _repo;
  StreamSubscription<List<SpaceModel>>? _sub;

  List<SpaceModel> _spaces;
  bool _loading = true;
  String? _error;

  List<SpaceModel> get spaces => _spaces;
  bool get loading => _loading;
  String? get error => _error;

  void startListening() {
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();

    _sub = _repo.getSpacesStream().listen(
      (spaces) {
        _spaces = spaces;
        _loading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  /// Check-in increments occupancy using Firestore transaction.
  /// Returns created `checkins/{id}` document id when successful.
  Future<String?> checkIn({
    required String spaceId,
    required CheckinModel checkin,
  }) async {
    final id = await _repo.checkIn(spaceId: spaceId, checkin: checkin);
    if (id == null) {
      _error = 'Space is full';
      notifyListeners();
    }
    return id;
  }

  Future<void> checkOut({
    required String spaceId,
    required String checkinId,
  }) async {
    await _repo.checkOut(spaceId: spaceId, checkinId: checkinId);
  }

  Future<void> addSpace(SpaceModel space) => _repo.addSpace(space);

  Future<void> updateSpace(String spaceId, Map<String, dynamic> data) =>
      _repo.updateSpace(spaceId, data);

  Future<void> deleteSpace(String spaceId) => _repo.deleteSpace(spaceId);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class BookingProvider extends ChangeNotifier {
  BookingProvider({required BookingRepository bookingRepo})
      : _repo = bookingRepo,
        _myBookings = [];

  final BookingRepository _repo;
  StreamSubscription<List<BookingModel>>? _sub;

  List<BookingModel> _myBookings;
  bool _loading = false;

  List<BookingModel> get myBookings => _myBookings;
  bool get loading => _loading;

  /// Loads live booking updates for the current user.
  void loadMyBookings(String userId) {
    _sub?.cancel();
    _loading = true;
    notifyListeners();

    _sub = _repo.getUserBookingsStream(userId).listen(
      (bookings) {
        _myBookings = bookings;
        _loading = false;
        notifyListeners();
      },
      onError: (e) {
        _loading = false;
        notifyListeners();
      },
    );
  }

  Future<void> cancelBooking(String bookingId) async {
    await _repo.cancelBooking(bookingId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

