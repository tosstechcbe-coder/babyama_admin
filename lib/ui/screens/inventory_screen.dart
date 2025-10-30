// lib/ui/screens/inventory_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final Color primary = const Color(0xFF754E99);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Inventory Management"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: "Add Medicine",
            onPressed: _addItemDialog,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('inventory').snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("No inventory items found."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              final stock = data['stock'] ?? 0;

              return Card(
                child: ListTile(
                  title: Text(data['name'] ?? ''),
                  subtitle: Text("Stock: $stock | Price: ₹${data['price'] ?? 0}"),
                  trailing: Wrap(spacing: 8, children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () => _updateItemDialog(id, data),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => FirebaseFirestore.instance
                          .collection('inventory')
                          .doc(id)
                          .delete(),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _addItemDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Medicine"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
            const SizedBox(height: 8),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Price")),
            const SizedBox(height: 8),
            TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: "Stock")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('inventory')
                  .doc(nameCtrl.text)
                  .set({
                'name': nameCtrl.text,
                'price': double.tryParse(priceCtrl.text) ?? 0,
                'stock': int.tryParse(stockCtrl.text) ?? 0,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _updateItemDialog(String id, Map<String, dynamic> data) {
    final stockCtrl = TextEditingController(text: data['stock'].toString());
    final priceCtrl = TextEditingController(text: data['price'].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Update ${data['name']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: "Stock")),
            const SizedBox(height: 8),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Price")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('inventory').doc(id).update({
                'stock': int.tryParse(stockCtrl.text) ?? 0,
                'price': double.tryParse(priceCtrl.text) ?? 0,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
