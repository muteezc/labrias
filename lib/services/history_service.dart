import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/analysis_history.dart';

class HistoryService {
  static const String _key = 'analysis_history';

  bool get _isFirebaseReady {
    try {
      return FirebaseAuth.instance.currentUser != null;
    } catch (e) {
      return false;
    }
  }

  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  Future<void> saveAnalysis(AnalysisHistory history) async {
    if (!_isFirebaseReady) {
      debugPrint('Mode Tamu: Riwayat tidak disimpan.');
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('history')
          .doc(history.id)
          .set(history.toMap());
    } catch (e) {
      debugPrint('Gagal menyimpan ke Firestore: $e');
    }
  }

  Future<List<AnalysisHistory>> getHistory() async {
    if (!_isFirebaseReady) {
      return []; // Tamu tidak punya riwayat
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .get();
      
      return snapshot.docs.map((doc) => AnalysisHistory.fromMap(doc.data())).toList();
    } catch (e) {
      debugPrint('Gagal memuat dari Firestore: $e');
      return [];
    }
  }

  Future<void> deleteHistory(String id) async {
    if (!_isFirebaseReady) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('history')
          .doc(id)
          .delete();
    } catch (e) {
      debugPrint('Gagal menghapus di Firestore: $e');
    }
  }

  Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
