// ignore_for_file: unused_import

import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:universal_html/html.dart' as html;

class BulkImportPage extends StatefulWidget {
  const BulkImportPage({super.key});

  @override
  State<BulkImportPage> createState() => _BulkImportPageState();
}

class _BulkImportPageState extends State<BulkImportPage> {
  List<List<dynamic>> _rows = [];
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulk Import Users')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _pickCsv,
                  child: const Text('Choose CSV'),
                ),
                if (_rows.isNotEmpty)
                  ElevatedButton(
                    onPressed: _loading ? null : _import,
                    child: _loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator())
                        : const Text('Import'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            Expanded(
              child: _rows.isEmpty
                  ? const Center(child: Text('No file chosen.'))
                  : ListView.builder(
                      itemCount: _rows.length,
                      itemBuilder: (_, i) => Text(_rows[i].join(' | ')),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCsv() async {
    try {
      final input = html.FileUploadInputElement()..accept = '.csv';
      input.click();
      await input.onChange.first;
      if (input.files == null || input.files!.isEmpty) return;

      final file = input.files!.first;
      final reader = html.FileReader();
      reader.readAsText(file);
      await reader.onLoad.first;

      final csvText = reader.result as String;
      final rows = const CsvToListConverter().convert(csvText);
      setState(() {
        _rows = rows;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _import() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      // Expect columns: uid,name,email,role,phone
      for (int i = 1; i < _rows.length; i++) {
        final r = _rows[i];
        final uid = r[0].toString();
        final name = r[1].toString();
        final email = r[2].toString();
        final role = r[3].toString();
        final phone = r.length > 4 ? r[4].toString() : '';

        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'name': name,
          'email': email,
          'role': role,
          'phone': phone,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Import complete')));
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }
}
