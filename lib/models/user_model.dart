import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? gender;
  final String? preferredGender;
  final int age;
  final List<String> interests;
  final PreferredAgeRange preferredAgeRange;
  final List<String> matchedWith;
  final DateTime createdAt;
  final String? photoUrl; // Added profile photo URL

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.gender,
    this.preferredGender,
    required this.age,
    required this.interests,
    required this.preferredAgeRange,
    this.matchedWith = const [],
    required this.createdAt,
    this.photoUrl, // Added to constructor
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'gender': gender,
      'preferredGender': preferredGender,
      'age': age,
      'interests': interests,
      'matchedWith': matchedWith,
      'photoUrl': photoUrl, // Added to map
      'answers': {'preferredAgeRange': preferredAgeRange.toMap()},
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final answers = data['answers'] as Map<String, dynamic>? ?? {};
    final ageRangeData =
        answers['preferredAgeRange'] as Map<String, dynamic>? ?? {};

    return UserModel(
      uid: data['uid'] as String? ?? doc.id,
      name: data['name'] as String? ?? 'Unknown User', // Better fallback
      email: data['email'] as String? ?? '',
      gender: data['gender'] as String?,
      preferredGender: data['preferredGender'] as String?,
      age: (data['age'] as num?)?.toInt() ?? 0,
      interests: List<String>.from(data['interests'] as List? ?? []),
      matchedWith: List<String>.from(data['matchedWith'] as List? ?? []),
      photoUrl: data['photoUrl'] as String?, // Added
      preferredAgeRange: PreferredAgeRange.fromMap(ageRangeData),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] as String? ?? '',
      name: data['name'] as String? ?? 'Unknown User', // Better fallback
      email: data['email'] as String? ?? '',
      gender: data['gender'] as String?,
      preferredGender: data['preferredGender'] as String?,
      age: (data['age'] as num?)?.toInt() ?? 0,
      interests: List<String>.from(data['interests'] as List? ?? []),
      matchedWith: List<String>.from(data['matchedWith'] as List? ?? []),
      photoUrl: data['photoUrl'] as String?, // Added
      preferredAgeRange: PreferredAgeRange.fromMap(
        data['answers']?['preferredAgeRange'] as Map<String, dynamic>? ?? {},
      ),
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.parse(
              data['createdAt'] as String? ?? DateTime.now().toString(),
            ),
    );
  }

  // Helper method to get initials for avatar
  String get initials {
    final parts = name.split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts.last[0]}'.toUpperCase();
  }
}

class PreferredAgeRange {
  final int min;
  final int max;

  PreferredAgeRange({required this.min, required this.max}) {
    assert(min >= 18 && max >= 18, 'Age ranges must be 18+');
  }

  Map<String, dynamic> toMap() {
    return {'min': min, 'max': max};
  }

  factory PreferredAgeRange.fromMap(Map<String, dynamic> map) {
    return PreferredAgeRange(
      min: (map['min'] as int?)?.clamp(18, 100) ?? 18,
      max: (map['max'] as int?)?.clamp(18, 100) ?? 100,
    );
  }
}
