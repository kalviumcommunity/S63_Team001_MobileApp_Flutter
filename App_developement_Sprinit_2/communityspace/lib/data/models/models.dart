import 'package:cloud_firestore/cloud_firestore.dart';

enum OccupancyStatus { available, moderate, crowded, full, closed }

enum BookingStatus { confirmed, cancelled, completed, noShow }

enum UserRole { resident, admin, security }

class SpaceModel {
  final String id;
  final String name;
  final String type; // gym | hall | parking | pool | clubhouse
  final String description;
  final String imageUrl;
  final int maxCapacity;
  int currentOccupancy;
  final bool isOpen;
  final String openTime; // "06:00"
  final String closeTime; // "22:00"
  final int floorNumber;
  final List<String> rules;
  final List<String> amenities;
  final bool bookingRequired;
  final int slotDurationMinutes; // 30 or 60
  final Timestamp createdAt;

  SpaceModel({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.imageUrl,
    required this.maxCapacity,
    required this.currentOccupancy,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    required this.floorNumber,
    required this.rules,
    required this.amenities,
    required this.bookingRequired,
    required this.slotDurationMinutes,
    required this.createdAt,
  });

  double get occupancyPercent =>
      maxCapacity == 0 ? 0 : currentOccupancy / maxCapacity;

  bool get isFull => currentOccupancy >= maxCapacity;

  OccupancyStatus get status {
    if (!isOpen) return OccupancyStatus.closed;
    if (isFull) return OccupancyStatus.full;
    if (occupancyPercent > 0.8) return OccupancyStatus.crowded;
    if (occupancyPercent > 0.5) return OccupancyStatus.moderate;
    return OccupancyStatus.available;
  }

  static SpaceModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SpaceModel(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      type: (data['type'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      imageUrl: (data['imageUrl'] ?? '') as String,
      maxCapacity: (data['maxCapacity'] ?? 0) as int,
      currentOccupancy: (data['currentOccupancy'] ?? 0) as int,
      isOpen: (data['isOpen'] ?? false) as bool,
      openTime: (data['openTime'] ?? '06:00') as String,
      closeTime: (data['closeTime'] ?? '22:00') as String,
      floorNumber: (data['floorNumber'] ?? 0) as int,
      rules: (data['rules'] ?? const <String>[]) as List<String>,
      amenities: (data['amenities'] ?? const <String>[]) as List<String>,
      bookingRequired: (data['bookingRequired'] ?? true) as bool,
      slotDurationMinutes: (data['slotDurationMinutes'] ?? 30) as int,
      createdAt: (data['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    final map = <String, dynamic>{
      'name': name,
      'type': type,
      'description': description,
      'imageUrl': imageUrl,
      'maxCapacity': maxCapacity,
      'currentOccupancy': currentOccupancy,
      'isOpen': isOpen,
      'openTime': openTime,
      'closeTime': closeTime,
      'floorNumber': floorNumber,
      'rules': rules,
      'amenities': amenities,
      'bookingRequired': bookingRequired,
      'slotDurationMinutes': slotDurationMinutes,
      'createdAt': createdAt,
    };
    if (includeId) map['id'] = id;
    return map;
  }
}

class BookingModel {
  final String id;
  final String spaceId;
  final String spaceName;
  final String userId;
  final String userName;
  final String userFlat;
  final DateTime startTime;
  final DateTime endTime;
  final BookingStatus status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Timestamp createdAt;

  const BookingModel({
    required this.id,
    required this.spaceId,
    required this.spaceName,
    required this.userId,
    required this.userName,
    required this.userFlat,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.checkInTime,
    required this.checkOutTime,
    required this.createdAt,
  });

  bool get canCancel => startTime.difference(DateTime.now()).inHours >= 2;

  static BookingStatus _parseStatus(String? v) {
    switch (v) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'completed':
        return BookingStatus.completed;
      case 'no_show':
        return BookingStatus.noShow;
      default:
        return BookingStatus.confirmed;
    }
  }

  static BookingModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      spaceId: (data['spaceId'] ?? '') as String,
      spaceName: (data['spaceName'] ?? '') as String,
      userId: (data['userId'] ?? '') as String,
      userName: (data['userName'] ?? '') as String,
      userFlat: (data['userFlat'] ?? '') as String,
      startTime:
          (data['startTime'] as Timestamp).toDate(),
      endTime:
          (data['endTime'] as Timestamp).toDate(),
      status: _parseStatus(data['status'] as String?),
      checkInTime: (data['checkInTime'] as Timestamp?)?.toDate(),
      checkOutTime: (data['checkOutTime'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    String statusStr;
    switch (status) {
      case BookingStatus.confirmed:
        statusStr = 'confirmed';
        break;
      case BookingStatus.cancelled:
        statusStr = 'cancelled';
        break;
      case BookingStatus.completed:
        statusStr = 'completed';
        break;
      case BookingStatus.noShow:
        statusStr = 'no_show';
        break;
    }

    return {
      'spaceId': spaceId,
      'spaceName': spaceName,
      'userId': userId,
      'userName': userName,
      'userFlat': userFlat,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': statusStr,
      'checkInTime': checkInTime == null ? null : Timestamp.fromDate(checkInTime!),
      'checkOutTime': checkOutTime == null ? null : Timestamp.fromDate(checkOutTime!),
      'createdAt': createdAt,
    };
  }
}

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

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.flatNumber,
    required this.tower,
    required this.role,
    required this.fcmToken,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;

  static UserRole _parseRole(String? v) {
    switch (v) {
      case 'admin':
        return UserRole.admin;
      case 'security':
        return UserRole.security;
      case 'resident':
      default:
        return UserRole.resident;
    }
  }

  static UserModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: (data['name'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      flatNumber: (data['flatNumber'] ?? '') as String,
      tower: (data['tower'] ?? '') as String,
      role: _parseRole(data['role'] as String?),
      fcmToken: data['fcmToken'] as String?,
      createdAt: (data['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    String roleStr;
    switch (role) {
      case UserRole.resident:
        roleStr = 'resident';
        break;
      case UserRole.admin:
        roleStr = 'admin';
        break;
      case UserRole.security:
        roleStr = 'security';
        break;
    }
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'flatNumber': flatNumber,
      'tower': tower,
      'role': roleStr,
      'fcmToken': fcmToken,
      'createdAt': createdAt,
    };
  }
}

class CheckinModel {
  final String id;
  final String userId;
  final String userName;
  final String flatNumber;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String? bookingId;

  const CheckinModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.flatNumber,
    required this.checkInTime,
    required this.checkOutTime,
    required this.bookingId,
  });

  bool get isCheckedOut => checkOutTime != null;

  static CheckinModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CheckinModel(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      userName: (data['userName'] ?? '') as String,
      flatNumber: (data['flatNumber'] ?? '') as String,
      checkInTime: (data['checkInTime'] as Timestamp).toDate(),
      checkOutTime: (data['checkOutTime'] as Timestamp?)?.toDate(),
      bookingId: data['bookingId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'flatNumber': flatNumber,
      'checkInTime': Timestamp.fromDate(checkInTime),
      'checkOutTime':
          checkOutTime == null ? null : Timestamp.fromDate(checkOutTime!),
      'bookingId': bookingId,
    };
  }
}

