import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorsList extends StatefulWidget {
  const DoctorsList({super.key});

  @override
  State<DoctorsList> createState() => _DoctorsListState();
}

class _DoctorsListState extends State<DoctorsList> {
  final Color primary = const Color(0xFF754E99);
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Doctors Management"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        onPressed: () => _showDoctorDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by name or specialty",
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
                  .collection('doctors')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs.where((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  final name = (d['name'] ?? '').toString().toLowerCase();
                  final sp = (d['specialty'] ?? '').toString().toLowerCase();
                  return name.contains(searchQuery) || sp.contains(searchQuery);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No doctors found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final d = doc.data() as Map<String, dynamic>;
                    final available = d['available'] == true;
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: available ? Colors.green : Colors.grey,
                          child: const Icon(Icons.local_hospital, color: Colors.white),
                        ),
                        title: Text(d['name'] ?? 'Doctor'),
                        subtitle: Text(d['specialty'] ?? 'Specialist'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: available,
                              activeThumbColor: primary,
                              onChanged: (val) async {
                                await FirebaseFirestore.instance
                                    .collection('doctors')
                                    .doc(doc.id)
                                    .update({'available': val});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueAccent),
                              onPressed: () => _showDoctorDialog(context, docId: doc.id, data: d),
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

  // ---------------------- ADD/EDIT DOCTOR ----------------------
  void _showDoctorDialog(BuildContext context, {String? docId, Map<String, dynamic>? data}) {
    final nameCtrl = TextEditingController(text: data?['name']);
    final specialtyCtrl = TextEditingController(text: data?['specialty']);
    final phoneCtrl = TextEditingController(text: data?['phone']);
    final emailCtrl = TextEditingController(text: data?['email']);
    final availabilityCtrl = TextEditingController(text: data?['availability'] ?? 'Morning Shift');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(docId == null ? 'Add Doctor' : 'Edit Doctor',
            style: TextStyle(color: primary)),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _inputField(nameCtrl, 'Name'),
              _inputField(specialtyCtrl, 'Specialty'),
              _inputField(phoneCtrl, 'Phone'),
              _inputField(emailCtrl, 'Email'),
              _inputField(availabilityCtrl, 'Availability (e.g. Morning Shift)'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              final dataToSave = {
                'name': nameCtrl.text,
                'specialty': specialtyCtrl.text,
                'phone': phoneCtrl.text,
                'email': emailCtrl.text,
                'availability': availabilityCtrl.text,
                'available': data?['available'] ?? true,
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (docId == null) {
                await FirebaseFirestore.instance.collection('doctors').add(dataToSave);
              } else {
                await FirebaseFirestore.instance.collection('doctors').doc(docId).update(dataToSave);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------------- DELETE CONFIRM ----------------------
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Doctor?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('doctors').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ---------------------- HELPER INPUT FIELD ----------------------
  Widget _inputField(TextEditingController ctrl, String label) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TextField(
          controller: ctrl,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
}
