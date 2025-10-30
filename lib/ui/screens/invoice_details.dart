// lib/ui/screens/invoice_details.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class InvoiceDetails extends StatelessWidget {
  final String invoiceId;
  const InvoiceDetails({super.key, required this.invoiceId, required invoiceData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Invoice Details")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('invoices').doc(invoiceId).get(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.hasData || !snap.data!.exists) {
            return const Center(child: Text("Invoice not found."));
          }

          final data = snap.data!.data() as Map<String, dynamic>;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Patient: ${data['patientName']}", style: const TextStyle(fontSize: 20)),
                Text("Doctor: ${data['doctorName']}"),
                Text("Amount: ₹${data['amount']}"),
                Text("Mode: ${data['mode']}"),
                Text("Date: ${DateFormat('dd MMM yyyy hh:mm a').format((data['createdAt'] as Timestamp).toDate())}"),
              ],
            ),
          );
        },
      ),
    );
  }
}
