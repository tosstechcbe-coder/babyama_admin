import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final unreadCountProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('notifications')
      .where('read', isEqualTo: false)
      .snapshots()
      .map((s) => s.docs.length);
});
