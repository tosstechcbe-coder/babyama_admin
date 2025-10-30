import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
// ignore: unused_import
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportHelper {
  static get Printing => null;

  /// 🔹 Export a Firestore collection to CSV
  static Future<void> exportCollectionToCSV(String collectionName) async {
    final snapshot = await FirebaseFirestore.instance.collection(collectionName).get();

    if (snapshot.docs.isEmpty) {
      print("⚠️ No data found for $collectionName");
      return;
    }

    // Convert to rows
    List<List<dynamic>> rows = [];
    final first = snapshot.docs.first.data();
    rows.add(first.keys.toList()); // header

    for (var doc in snapshot.docs) {
      final map = doc.data();
      rows.add(map.values.map((v) => v is Timestamp ? v.toDate().toString() : v.toString()).toList());
    }

    final csvData = const ListToCsvConverter().convert(rows);
    final fileName = "${collectionName}_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv";

    final file = File(fileName);
    await file.writeAsString(csvData);
    print("✅ CSV saved: $fileName");
  }

  /// 🔹 Export Firestore data to PDF
  static Future<void> exportToPDF({
    required String title,
    required List<Map<String, dynamic>> data,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text(title, style: const pw.TextStyle(fontSize: 22))),
          pw.Table.fromTextArray(
            headers: data.first.keys.toList(),
            data: data
                .map((row) =>
                    row.values.map((v) => v is Timestamp ? v.toDate().toString() : v.toString()).toList())
                .toList(),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(bytes: Uint8List.fromList(bytes), filename: "$title.pdf");
  }

  /// 🔹 Custom export function by date range
  static Future<List<Map<String, dynamic>>> fetchDataByDate({
    required String collection,
    required DateTime start,
    required DateTime end,
  }) async {
    final query = await FirebaseFirestore.instance
        .collection(collection)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();

    return query.docs.map((d) => d.data()).toList();
  }
}
