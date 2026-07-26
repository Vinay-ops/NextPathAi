import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FirebaseService {
  bool get isInitialized => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth {
    if (!isInitialized) {
      throw Exception('Firebase is not configured yet. Use demo login or add Firebase config.');
    }
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    if (!isInitialized) {
      throw Exception('Firebase is not configured yet. Add Firebase config to use database features.');
    }
    return FirebaseFirestore.instance;
  }

  FirebaseStorage get _storage {
    if (!isInitialized) {
      throw Exception('Firebase is not configured yet. Add Firebase config to use storage features.');
    }
    return FirebaseStorage.instance;
  }

  // Auth methods
  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      GoogleAuthProvider authProvider = GoogleAuthProvider();
      return await _auth.signInWithPopup(authProvider);
    } else {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        throw Exception('Google sign-in was cancelled.');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await GoogleSignIn().signOut();
    }
    await _auth.signOut();
  }

  User? get currentUser => isInitialized ? FirebaseAuth.instance.currentUser : null;
  Stream<User?> get authStateChanges =>
      isInitialized ? FirebaseAuth.instance.authStateChanges() : const Stream<User?>.empty();

  // Firestore methods
  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<DocumentSnapshot> getUserData(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }

  Future<void> saveAssessment(String uid, Map<String, dynamic> assessment) async {
    await _firestore.collection('users').doc(uid).collection('assessments').add(assessment);
  }

  Future<Map<String, dynamic>?> getLatestAssessment(String uid) async {
    final snapshot = await _firestore.collection('users')
        .doc(uid)
        .collection('assessments')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.data();
    }
    return null;
  }

  Future<void> saveSavedCareer(String uid, Map<String, dynamic> career) async {
    await _firestore.collection('users').doc(uid).collection('savedCareers').add(career);
  }

  // Chat session methods
  Future<String> saveChatSession(String uid, List<Map<String, dynamic>> messages, {String? sessionId}) async {
    final col = _firestore.collection('users').doc(uid).collection('chatSessions');
    final data = {
      'messages': messages,
      'updatedAt': DateTime.now().toIso8601String(),
      'preview': messages.isNotEmpty
          ? (messages.firstWhere((m) => m['isUser'] == true, orElse: () => messages.first)['text'] as String? ?? '')
                .substring(0, messages.first['text'].toString().length.clamp(0, 60))
          : 'Empty session',
    };
    if (sessionId != null) {
      await col.doc(sessionId).set(data, SetOptions(merge: true));
      return sessionId;
    } else {
      data['createdAt'] = DateTime.now().toIso8601String();
      final doc = await col.add(data);
      return doc.id;
    }
  }

  Future<List<Map<String, dynamic>>> getAllChatSessions(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('chatSessions')
        .orderBy('updatedAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  Future<List<Map<String, dynamic>>> getSavedCareers(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).collection('savedCareers').get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // Storage methods
  Future<String> uploadResume(String uid, String filePath) async {
    final ref = _storage.ref().child('resumes/$uid/${DateTime.now().millisecondsSinceEpoch}.pdf');
    // For web, implementation would differ; this is a placeholder
    return ref.fullPath;
  }
}
