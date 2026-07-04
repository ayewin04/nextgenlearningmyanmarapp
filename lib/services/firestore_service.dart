// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';
import '../models/exam_model.dart';
// import '../models/vocabulary_model.dart'; // Temporarily commented out

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all exams
  Future<List<ExamModel>> getExams() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('exams')
          .get();
      
      return snapshot.docs
          .map((doc) => ExamModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load exams: $e');
    }
  }

  // Get questions by exam and level
  Future<List<QuestionModel>> getQuestions({
    required String exam,
    String? level,
    String? category,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore
          .collection('questions')
          .where('exam', isEqualTo: exam);
      
      if (level != null) {
        query = query.where('level', isEqualTo: level);
      }
      
      if (category != null) {
        query = query.where('category', isEqualTo: category);
      }
      
      QuerySnapshot snapshot = await query
          .limit(limit)
          .get();
      
      return snapshot.docs
          .map((doc) => QuestionModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load questions: $e');
    }
  }

  // Get vocabulary by exam and level - TEMPORARILY COMMENTED OUT
  // Future<List<VocabularyModel>> getVocabulary({
  //   required String exam,
  //   String? level,
  //   int limit = 50,
  // }) async {
  //   try {
  //     Query query = _firestore
  //         .collection('vocabulary')
  //         .where('exam', isEqualTo: exam);
  //     
  //     if (level != null) {
  //       query = query.where('level', isEqualTo: level);
  //     }
  //     
  //     QuerySnapshot snapshot = await query
  //         .limit(limit)
  //         .get();
  //     
  //     return snapshot.docs
  //         .map((doc) => VocabularyModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
  //         .toList();
  //   } catch (e) {
  //     throw Exception('Failed to load vocabulary: $e');
  //   }
  // }

  // Save user progress
  Future<void> saveUserProgress({
    required String userId,
    required String exam,
    required String questionId,
    required bool isCorrect,
    required int points,
  }) async {
    try {
      DocumentReference progressRef = _firestore
          .collection('user_progress')
          .doc('$userId-$exam');
      
      await progressRef.set({
        'userId': userId,
        'exam': exam,
        'lastPracticed': FieldValue.serverTimestamp(),
        'questionsAnswered': FieldValue.increment(1),
        'correctAnswers': FieldValue.increment(isCorrect ? 1 : 0),
        'totalPoints': FieldValue.increment(isCorrect ? points : 0),
        'questionHistory': FieldValue.arrayUnion([questionId]),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to save progress: $e');
    }
  }

  // Get user progress
  Future<Map<String, dynamic>?> getUserProgress({
    required String userId,
    required String exam,
  }) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('user_progress')
          .doc('$userId-$exam')
          .get();
      
      return doc.exists ? doc.data() as Map<String, dynamic>? : null;
    } catch (e) {
      throw Exception('Failed to load progress: $e');
    }
  }

  // Get leaderboard
  Future<List<Map<String, dynamic>>> getLeaderboard({
    required String exam,
    int limit = 10,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('user_progress')
          .where('exam', isEqualTo: exam)
          .orderBy('totalPoints', descending: true)
          .limit(limit)
          .get();
      
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      throw Exception('Failed to load leaderboard: $e');
    }
  }

  // Stream for real-time user progress
  Stream<DocumentSnapshot> streamUserProgress({
    required String userId,
    required String exam,
  }) {
    return _firestore
        .collection('user_progress')
        .doc('$userId-$exam')
        .snapshots();
  }
}