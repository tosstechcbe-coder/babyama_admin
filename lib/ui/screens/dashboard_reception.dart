// lib/ui/screens/dashboard_reception.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardReception extends StatefulWidget {
  const DashboardReception({super.key});

  @override
  State<DashboardReception> createState() => _DashboardReceptionState();
}

class _DashboardReceptionState extends State<DashboardReception> {
  final Color primary = const Color(0xFF754E99);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Reception Dashboard"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _createAppointmentDialog,
            tooltip: "Add Appointment",
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .orderBy('date')
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text("No appointments found."));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final appt = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.deepPurple),
                  title: Text(appt['patientName'] ?? ''),
                  subtitle: Text("${appt['doctorName']} • ${appt['time']}"),
                  trailing: DropdownButton<String>(
                    value: appt['status'] ?? 'booked',
                    underline: Container(),
                    items: const [
                      DropdownMenuItem(value: 'booked', child: Text('Booked')),
                      DropdownMenuItem(value: 'checked_in', child: Text('Checked In')),
                      DropdownMenuItem(value: 'consulted', child: Text('Consulted')),
                      DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                    ],
                    onChanged: (v) {
                      FirebaseFirestore.instance
                          .collection('appointments')
                          .doc(id)
                          .update({'status': v});
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _createAppointmentDialog() {
    final patientCtrl = TextEditingController();
    final doctorCtrl = TextEditingController();
    final timeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create Appointment"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: patientCtrl, decoration: const InputDecoration(labelText: "Patient Name")),
            const SizedBox(height: 8),
            TextField(controller: doctorCtrl, decoration: const InputDecoration(labelText: "Doctor Name")),
            const SizedBox(height: 8),
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: "Time")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('appointments').add({
                'patientName': patientCtrl.text,
                'doctorName': doctorCtrl.text,
                'time': timeCtrl.text,
                'date': DateTime.now(),
                'status': 'booked',
                'createdAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
