import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/models.dart';

class AuthRepository {
  AuthRepository();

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
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = cred.user!.uid;
    final model = UserModel(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      flatNumber: flatNumber.trim(),
      tower: tower.trim(),
      role: UserRole.resident,
      fcmToken: null,
      createdAt: Timestamp.now(),
    );

    await _db.collection('users').doc(uid).set(model.toMap());
    return model;
  }

  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = cred.user!.uid;
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw StateError('User profile missing. Register again.');
    }
    return UserModel.fromFirestore(doc);
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserModel?> getCurrentUserModel() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({'fcmToken': token});
  }
}

class SpaceRepository {
  SpaceRepository();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<SpaceModel>> getSpacesStream() {
    return _db
        .collection('spaces')
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(SpaceModel.fromFirestore).toList());
  }

  Future<SpaceModel?> getSpace(String spaceId) async {
    final doc = await _db.collection('spaces').doc(spaceId).get();
    if (!doc.exists) return null;
    return SpaceModel.fromFirestore(doc);
  }

  Future<void> addSpace(SpaceModel space) async {
    final ref = space.id.isEmpty ? _db.collection('spaces').doc() : _db.collection('spaces').doc(space.id);

    await ref.set(space.toMap(includeId: false)..remove('id'));
  }

  Future<void> updateSpace(String spaceId, Map<String, dynamic> data) async {
    await _db.collection('spaces').doc(spaceId).update(data);
  }

  Future<void> deleteSpace(String spaceId) async {
    await _db.collection('spaces').doc(spaceId).delete();
  }

  /// Transaction-safe check-in that increments `currentOccupancy`.
  /// Returns the created check-in document id, or `null` if full.
  Future<String?> checkIn({
    required String spaceId,
    required CheckinModel checkin,
  }) async {
    return _db.runTransaction((tx) async {
      final ref = _db.collection('spaces').doc(spaceId);
      final snap = await tx.get(ref);
      if (!snap.exists) return null;

      final data = snap.data() as Map<String, dynamic>;
      final current = (data['currentOccupancy'] ?? 0) as int;
      final max = (data['maxCapacity'] ?? 0) as int;

      if (current >= max) return null;

      tx.update(ref, {'currentOccupancy': current + 1});

      final checkinRef = checkin.id.isEmpty
          ? ref.collection('checkins').doc()
          : ref.collection('checkins').doc(checkin.id);

      tx.set(checkinRef, checkin.toMap());
      return checkinRef.id;
    });
  }

  Future<void> checkOut({
    required String spaceId,
    required String checkinId,
  }) async {
    await _db.runTransaction((tx) async {
      final spaceRef = _db.collection('spaces').doc(spaceId);
      final spaceSnap = await tx.get(spaceRef);
      if (!spaceSnap.exists) return;

      final spaceData = spaceSnap.data() as Map<String, dynamic>;
      final current = (spaceData['currentOccupancy'] ?? 0) as int;

      // Avoid decrementing below 0.
      tx.update(spaceRef, {'currentOccupancy': current <= 0 ? 0 : current - 1});

      final checkinRef = spaceRef.collection('checkins').doc(checkinId);
      tx.update(checkinRef, {'checkOutTime': FieldValue.serverTimestamp()});
    });
  }
}

class BookingRepository {
  BookingRepository();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<BookingModel>> getUserBookingsStream(String userId) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());
  }

  Future<List<BookingModel>> getSpaceBookingsForDate(
    String spaceId,
    DateTime date,
  ) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

    final query = await _db
        .collection('bookings')
        .where('spaceId', isEqualTo: spaceId)
        .where('status', isEqualTo: 'confirmed')
        .where('startTime', isLessThan: Timestamp.fromDate(endOfDay))
        .where('endTime', isGreaterThan: Timestamp.fromDate(startOfDay))
        .get();

    return query.docs.map(BookingModel.fromFirestore).toList();
  }

  Future<bool> isSlotAvailable({
    required String spaceId,
    required DateTime start,
    required DateTime end,
  }) async {
    final query = await _db
        .collection('bookings')
        .where('spaceId', isEqualTo: spaceId)
        .where('status', isEqualTo: 'confirmed')
        .where('startTime', isLessThan: Timestamp.fromDate(end))
        .where('endTime', isGreaterThan: Timestamp.fromDate(start))
        .limit(1)
        .get();
    return query.docs.isEmpty;
  }

  Future<String> createBooking({
    required String spaceId,
    required String spaceName,
    required String userId,
    required String userName,
    required String userFlat,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final available = await isSlotAvailable(
      spaceId: spaceId,
      start: startTime,
      end: endTime,
    );
    if (!available) {
      throw StateError('Slot unavailable');
    }

    final docRef = _db.collection('bookings').doc();
    final model = BookingModel(
      id: docRef.id,
      spaceId: spaceId,
      spaceName: spaceName,
      userId: userId,
      userName: userName,
      userFlat: userFlat,
      startTime: startTime,
      endTime: endTime,
      status: BookingStatus.confirmed,
      checkInTime: null,
      checkOutTime: null,
      createdAt: Timestamp.now(),
    );

    await docRef.set(model.toMap());
    return docRef.id;
  }

  Future<void> cancelBooking(String bookingId) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }
}

