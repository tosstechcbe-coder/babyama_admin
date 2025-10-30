import 'package:cloud_firestore/cloud_firestore.dart';

class ExportService {
  static Future<void> exportCollectionCSV(String collection) async {
    final snap = await FirebaseFirestore.instance.collection(collection).get();
    await exportQuerySnapshotToCsv(collection, snap);
  }
  
  static Future<void> exportQuerySnapshotToCsv(String collection, QuerySnapshot<Map<String, dynamic>> snap) async {}
}
