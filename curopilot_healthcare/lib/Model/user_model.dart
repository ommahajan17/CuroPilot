import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String license;
  final String gender;
  final String hospitalId;
  final String role;
  final String status;
  final String profileImageUrl;
  final String ambulanceId;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.license,
    required this.gender,
    required this.hospitalId,
    required this.role,
    required this.status,
    this.profileImageUrl = '',
    this.ambulanceId = '',
    this.createdAt,
    this.lastLogin,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      license: map['license'] ?? '',
      gender: map['gender'] ?? '',
      hospitalId: map['hospitalId'] ?? '',
      role: map['role'] ?? 'paramedic',
      status: map['status'] ?? 'pending',
      profileImageUrl: map['profileImageUrl'] ?? '',
      ambulanceId: map['ambulanceId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      lastLogin: (map['lastLogin'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'license': license,
      'gender': gender,
      'hospitalId': hospitalId,
      'role': role,
      'status': status,
      'profileImageUrl': profileImageUrl,
      'ambulanceId': ambulanceId,
      'createdAt':
          createdAt != null
              ? Timestamp.fromDate(createdAt!)
              : FieldValue.serverTimestamp(),
      'lastLogin':
          lastLogin != null
              ? Timestamp.fromDate(lastLogin!)
              : FieldValue.serverTimestamp(),
    };
  }
}
