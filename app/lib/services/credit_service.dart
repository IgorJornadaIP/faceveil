import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreditService {
  final _db = FirebaseFirestore.instance;

  Stream<int> watchCredits() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection('users').doc(uid).snapshots().map(
          (s) => (s.data()?['photo_credits'] as num?)?.toInt() ?? 0,
        );
  }
}
