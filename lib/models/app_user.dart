import 'package:cloud_firestore/cloud_firestore.dart';

import 'skill.dart';

/// The player's profile, stored at users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.level,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final Level level;
  final DateTime createdAt;

  String get firstName => name.trim().split(' ').first;

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'level': level.name,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) => AppUser(
        uid: uid,
        name: data['name'] as String? ?? '',
        email: data['email'] as String? ?? '',
        level: Level.fromName(data['level'] as String?),
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  AppUser copyWith({String? name, Level? level}) => AppUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        level: level ?? this.level,
        createdAt: createdAt,
      );
}
