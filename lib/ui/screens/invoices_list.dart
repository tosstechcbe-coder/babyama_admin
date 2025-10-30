import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
// ignore: unused_import
import 'package:printing/printing.dart';

class InvoicesList extends StatefulWidget {
  const InvoicesList({super.key});

  @override
  State<InvoicesList> createState() => _InvoicesListState();
}

class _InvoicesListState extends State<InvoicesList> {
  final Color primary = const Color(0xFF754E99);
  String searchQuery = "";
  
  get Printing => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Invoices & Transactions"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by patient or mode",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('invoices')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs.where((doc) {
                  final inv = doc.data() as Map<String, dynamic>;
                  final name = (inv['patientName'] ?? '').toString().toLowerCase();
                  final mode = (inv['mode'] ?? '').toString().toLowerCase();
                  return name.contains(searchQuery) || mode.contains(searchQuery);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No transactions found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final inv = doc.data() as Map<String, dynamic>;
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long, color: Colors.grey),
                        title: Text(inv['patientName'] ?? 'Unknown Patient'),
                        subtitle: Text("₹${inv['amount'] ?? '0'} - ${inv['mode'] ?? 'Cash'}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _statusChip(inv['status'] ?? 'Pending'),
                            IconButton(
                              icon: const Icon(Icons.picture_as_pdf, color: Colors.deepOrange),
                              tooltip: "Export as PDF",
                              onPressed: () => _generateInvoicePDF(inv),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueAccent),
                              tooltip: "Change Status",
                              onPressed: () => _showStatusDialog(context, doc.id, inv['status']),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _confirmDelete(context, doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------- STATUS CHIP ----------------------
  Widget _statusChip(String status) {
    Color bg;
    switch (status) {
      case 'Paid':
        bg = Colors.green.withOpacity(0.2);
        break;
      case 'Refunded':
        bg = Colors.orange.withOpacity(0.2);
        break;
      default:
        bg = Colors.grey.withOpacity(0.2);
    }
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
      ),
    );
  }

  // ---------------------- CHANGE STATUS ----------------------
  void _showStatusDialog(BuildContext context, String docId, String currentStatus) {
    String? newStatus = currentStatus;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Update Status'),
        content: DropdownButtonFormField<String>(
          initialValue: newStatus,
          items: ['Pending', 'Paid', 'Refunded']
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (val) => newStatus = val,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('invoices')
                  .doc(docId)
                  .update({'status': newStatus});
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------------- DELETE INVOICE ----------------------
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Invoice?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('invoices').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ---------------------- PDF GENERATION ----------------------
  Future<void> _generateInvoicePDF(Map<String, dynamic> inv) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("Babyama Clinic",
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text("Invoice Receipt", style: const pw.TextStyle(fontSize: 18)),
                pw.Divider(),
                pw.SizedBox(height: 8),
                pw.Text("Invoice ID: ${inv['invoiceId'] ?? 'N/A'}"),
                pw.Text("Patient: ${inv['patientName'] ?? '-'}"),
                pw.Text("Date: ${(inv['createdAt'] as Timestamp?)?.toDate().toString().split(' ').first ?? '-'}"),
                pw.SizedBox(height: 12),
                pw.Text("Amount: ₹${inv['amount'] ?? 0}",
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Text("Mode of Payment: ${inv['mode'] ?? 'N/A'}"),
                pw.SizedBox(height: 12),
                pw.Text("Status: ${inv['status'] ?? 'Pending'}",
                    style: const pw.TextStyle(fontSize: 14)),
                pw.SizedBox(height: 24),
                pw.Text("Thank you for visiting Babyama Clinic!",
                    style: const pw.TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
