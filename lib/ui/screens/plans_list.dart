import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PlansList extends StatefulWidget {
  const PlansList({super.key});

  @override
  State<PlansList> createState() => _PlansListState();
}

class _PlansListState extends State<PlansList> {
  final Color primary = const Color(0xFF754E99);
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Subscription Plans"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        onPressed: () => _showPlanDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search plans by name",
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
                  .collection('plans')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data!.docs.where((doc) {
                  final p = doc.data() as Map<String, dynamic>;
                  final name = (p['name'] ?? '').toString().toLowerCase();
                  return name.contains(searchQuery);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No plans found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final p = doc.data() as Map<String, dynamic>;
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: p['active'] == true ? Colors.green : Colors.grey,
                          child: const Icon(Icons.subscriptions, color: Colors.white),
                        ),
                        title: Text(p['name'] ?? 'Plan'),
                        subtitle: Text("${p['duration'] ?? '-'}  •  ₹${p['price'] ?? 0}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: p['active'] ?? true,
                              activeThumbColor: primary,
                              onChanged: (val) async {
                                await FirebaseFirestore.instance
                                    .collection('plans')
                                    .doc(doc.id)
                                    .update({'active': val});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueAccent),
                              tooltip: "Edit",
                              onPressed: () => _showPlanDialog(context, docId: doc.id, data: p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              tooltip: "Delete",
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

  // -------------------- ADD / EDIT PLAN --------------------
  void _showPlanDialog(BuildContext context, {String? docId, Map<String, dynamic>? data}) {
    final nameCtrl = TextEditingController(text: data?['name']);
    final descCtrl = TextEditingController(text: data?['description']);
    final priceCtrl = TextEditingController(text: data?['price']?.toString());
    final durationCtrl = TextEditingController(text: data?['duration']);
    final subsCtrl = TextEditingController(text: data?['subscribers']?.toString() ?? "0");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(docId == null ? 'Add Plan' : 'Edit Plan', style: TextStyle(color: primary)),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _inputField(nameCtrl, 'Plan Name'),
              _inputField(descCtrl, 'Description'),
              _inputField(priceCtrl, 'Price (₹)', type: TextInputType.number),
              _inputField(durationCtrl, 'Duration (e.g. 12 months)'),
              _inputField(subsCtrl, 'Subscribers (optional)', type: TextInputType.number),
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
                'description': descCtrl.text,
                'price': double.tryParse(priceCtrl.text) ?? 0,
                'duration': durationCtrl.text,
                'active': data?['active'] ?? true,
                'subscribers': int.tryParse(subsCtrl.text) ?? 0,
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (docId == null) {
                await FirebaseFirestore.instance.collection('plans').add(dataToSave);
              } else {
                await FirebaseFirestore.instance.collection('plans').doc(docId).update(dataToSave);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // -------------------- DELETE CONFIRM --------------------
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Plan?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('plans').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // -------------------- HELPER FIELD --------------------
  Widget _inputField(TextEditingController ctrl, String label, {TextInputType? type}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
}
