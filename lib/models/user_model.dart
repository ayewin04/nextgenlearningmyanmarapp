import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final List<String> targetLanguages;
  final int streak;
  final int totalXP;
  final int level;
  final DateTime? createdAt;
  final Map<String, dynamic>? examProgress;
  final Map<String, dynamic>? settings;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.targetLanguages = const [],
    this.streak = 0,
    this.totalXP = 0,
    this.level = 1,
    this.createdAt,
    this.examProgress,
    this.settings,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      targetLanguages: List<String>.from(data['targetLanguages'] ?? []),
      streak: data['streak'] ?? 0,
      totalXP: data['totalXP'] ?? 0,
      level: data['level'] ?? 1,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      examProgress: data['examProgress'] ?? {},
      settings: data['settings'] ?? {},
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'targetLanguages': targetLanguages,
      'streak': streak,
      'totalXP': totalXP,
      'level': level,
      'createdAt': FieldValue.serverTimestamp(),
      'examProgress': examProgress,
      'settings': settings,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    List<String>? targetLanguages,
    int? streak,
    int? totalXP,
    int? level,
    DateTime? createdAt,
    Map<String, dynamic>? examProgress,
    Map<String, dynamic>? settings,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      targetLanguages: targetLanguages ?? this.targetLanguages,
      streak: streak ?? this.streak,
      totalXP: totalXP ?? this.totalXP,
      level: level ?? this.level,
      createdAt: createdAt ?? this.createdAt,
      examProgress: examProgress ?? this.examProgress,
      settings: settings ?? this.settings,
    );
  }
}