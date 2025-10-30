// lib/ui/screens/dashboard_pharmacy.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPharmacy extends StatefulWidget {
  const DashboardPharmacy({super.key});

  @override
  State<DashboardPharmacy> createState() => _DashboardPharmacyState();
}

class _DashboardPharmacyState extends State<DashboardPharmacy> {
  final Color primary = const Color(0xFF754E99);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Pharmacy Dashboard"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('prescriptions')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("No prescriptions available."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              return Card(
                child: ListTile(
                  title: Text(data['patientName'] ?? ''),
                  subtitle: Text("${data['medicine']} – ${data['dosage']}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: primary),
                    onPressed: () => _generateInvoice(data, id),
                    child: const Text("Generate Invoice"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _generateInvoice(Map<String, dynamic> data, String prescId) async {
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create Invoice"),
        content: TextField(
          controller: priceCtrl,
          decoration: const InputDecoration(labelText: "Amount (₹)"),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              final price = double.tryParse(priceCtrl.text) ?? 0;

              await FirebaseFirestore.instance.collection('invoices').add({
                'patientName': data['patientName'],
                'doctorName': data['doctorName'],
                'amount': price,
                'mode': 'Cash',
                'createdAt': FieldValue.serverTimestamp(),
              });

              // update stock
              final medicine = data['medicine'] ?? '';
              final stockDoc = await FirebaseFirestore.instance
                  .collection('inventory')
                  .doc(medicine)
                  .get();

              if (stockDoc.exists) {
                final current = stockDoc['stock'] ?? 0;
                await FirebaseFirestore.instance
                    .collection('inventory')
                    .doc(medicine)
                    .update({'stock': current - 1});
              }

              Navigator.pop(context);
            },
            child: const Text("Save Invoice"),
          ),
        ],
      ),
    );
  }
}
