import 'package:cloud_firestore/cloud_firestore.dart';

class SearchService {
  static Future<Map<String, List<QueryDocumentSnapshot>>> search(String q) async {
    final fs = FirebaseFirestore.instance;
    final results = <String, List<QueryDocumentSnapshot>>{};

    final qLower = q.trim().toLowerCase();
    if (qLower.isEmpty) return results;

    // Note: Firestore doesn’t support contains for strings well. This demo uses "where >= and < nextString"
    // Consider Algolia/Elastic for production search.

    final next = _nextPrefix(qLower);

    Future<List<QueryDocumentSnapshot>> run(String col, String field) async {
      final snap = await fs
          .collection(col)
          .where(field, isGreaterThanOrEqualTo: qLower)
          .where(field, isLessThan: next)
          .limit(10)
          .get();
      return snap.docs;
    }

    results['patients'] = await run('patients', 'nameLower');
    results['appointments'] = await run('appointments', 'patientNameLower');
    results['invoices'] = await run('invoices', 'patientNameLower');
    results['prescriptions'] = await run('prescriptions', 'patientNameLower');

    return results;
  }

  static String _nextPrefix(String s) {
    // e.g., "raja" -> "rajb" for range query
    final last = s.codeUnitAt(s.length - 1);
    return s.substring(0, s.length - 1) + String.fromCharCode(last + 1);
  }
}
