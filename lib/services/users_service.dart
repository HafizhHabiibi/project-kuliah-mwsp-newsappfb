import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// GET USER DATA (Real-time)
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserData() {
    final uid = _auth.currentUser!.uid;
    return _firestore.collection('users').doc(uid).snapshots();
  }

  /// UPDATE USER DATA
  Future<void> updateProfile({
    String? username,
    String? bio,
    String? photoUrl,
  }) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('users').doc(uid).update({
      if (username != null) 'username': username,
      if (bio != null) 'bio': bio,
      if (photoUrl != null) 'photoUrl': photoUrl,
    });
  }

  /// RESET PROFILE (hapus username + bio)
  Future<void> clearProfile() async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('users').doc(uid).update({
      'username': '',
      'bio': '',
      'photoUrl': '',
    });
  }
}
