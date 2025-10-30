// lib/ui/screens/dashboard_doctor.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardDoctor extends StatefulWidget {
  const DashboardDoctor({super.key});

  @override
  State<DashboardDoctor> createState() => _DashboardDoctorState();
}

class _DashboardDoctorState extends State<DashboardDoctor> {
  final Color primary = const Color(0xFF754E99);
  String doctorName = "Dr John Doe"; // you can set from auth later

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: Text("Doctor Dashboard – $doctorName"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('doctorName', isEqualTo: doctorName)
            .orderBy('date')
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text("No appointments found."));
          }

          final docs = snap.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final appt = docs[index].data() as Map<String, dynamic>;
              final status = appt['status'] ?? 'booked';
              final patient = appt['patientName'] ?? '-';
              final time = appt['time'] ?? '-';
              final docId = docs[index].id;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: status == 'consulted'
                        ? Colors.green
                        : status == 'cancelled'
                            ? Colors.redAccent
                            : primary.withOpacity(.2),
                    child: const Icon(Icons.person),
                  ),
                  title: Text(patient,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Time $time | Status: $status"),
                  trailing: PopupMenuButton<String>(
                    onSelected: (val) => _handleAction(val, docId, appt),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'view', child: Text('View Details')),
                      const PopupMenuItem(value: 'prescribe', child: Text('Add Prescription')),
                      const PopupMenuItem(value: 'consulted', child: Text('Mark Consulted')),
                      const PopupMenuItem(value: 'cancel', child: Text('Cancel Appointment')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _handleAction(String val, String docId, Map<String, dynamic> appt) {
    switch (val) {
      case 'view':
        _showAppointmentDetails(appt);
        break;
      case 'prescribe':
        _addPrescription(docId, appt);
        break;
      case 'consulted':
        FirebaseFirestore.instance
            .collection('appointments')
            .doc(docId)
            .update({'status': 'consulted'});
        break;
      case 'cancel':
        FirebaseFirestore.instance
            .collection('appointments')
            .doc(docId)
            .update({'status': 'cancelled'});
        break;
    }
  }

  void _showAppointmentDetails(Map<String, dynamic> appt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Patient Details – ${appt['patientName']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Doctor: ${appt['doctorName']}"),
            Text("Date: ${appt['date'].toDate()}"),
            Text("Time: ${appt['time']}"),
            Text("Status: ${appt['status']}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))
        ],
      ),
    );
  }

  void _addPrescription(String docId, Map<String, dynamic> appt) {
    final medCtrl = TextEditingController();
    final doseCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Prescription"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: medCtrl, decoration: const InputDecoration(labelText: "Medicine")),
            const SizedBox(height: 8),
            TextField(controller: doseCtrl, decoration: const InputDecoration(labelText: "Dosage")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('prescriptions').add({
                'appointmentId': docId,
                'patientName': appt['patientName'],
                'doctorName': appt['doctorName'],
                'medicine': medCtrl.text,
                'dosage': doseCtrl.text,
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
  