import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background,
      appBar: AppBar(
        title: const Text(
          "📦 Inventory Management",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Brand.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add_box_outlined, color: Brand.primary),
            label: const Text("Add Item", style: TextStyle(color: Brand.primary)),
            onPressed: () {
              _showAddDialog(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 16),
            Expanded(child: _buildInventoryTable()),
          ],
        ),
      ),
    );
  }

  /// 🔍 Search bar for filtering items
  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search items by name or category...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value.toLowerCase());
      },
    );
  }

  /// 📋 Inventory Table (Live Updates)
  Widget _buildInventoryTable() {
    final stream = FirebaseFirestore.instance
        .collection('inventory')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Text("No inventory items found. Click ‘Add Item’ to create one."),
          );
        }

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toLowerCase();
          final category = (data['category'] ?? '').toLowerCase();
          return _searchQuery.isEmpty ||
              name.contains(_searchQuery) ||
              category.contains(_searchQuery);
        }).toList();

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Brand.secondary),
              columns: const [
                DataColumn(label: Text("Item Name")),
                DataColumn(label: Text("Category")),
                DataColumn(label: Text("Stock")),
                DataColumn(label: Text("Price (₹)")),
                DataColumn(label: Text("Actions")),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final stock = data['stock'] ?? 0;

                return DataRow(
                  color: stock < 5
                      ? WidgetStateProperty.all(Colors.red.withOpacity(0.05))
                      : null,
                  cells: [
                    DataCell(Text(data['name'] ?? '-')),
                    DataCell(Text(data['category'] ?? '-')),
                    DataCell(
                      Text(
                        '$stock',
                        style: TextStyle(
                          color: stock < 5 ? Brand.error : Brand.textPrimary,
                          fontWeight:
                              stock < 5 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    DataCell(Text('${data['price'] ?? '0'}')),
                    DataCell(Row(
                      children: [
                        IconButton(
                          tooltip: "Edit Item",
                          icon: const Icon(Icons.edit,
                              color: Brand.primary, size: 20),
                          onPressed: () {
                            _showEditDialog(context, doc.id, data);
                          },
                        ),
                        IconButton(
                          tooltip: "Delete Item",
                          icon: const Icon(Icons.delete_outline,
                              color: Brand.error, size: 20),
                          onPressed: () {
                            _confirmDelete(context, doc.id);
                          },
                        ),
                      ],
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  /// ➕ Add Item Dialog
  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Inventory Item"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Item Name"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: "Category"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: "Stock Quantity"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: "Price (₹)"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('inventory').add({
                'name': nameCtrl.text.trim(),
                'category': categoryCtrl.text.trim(),
                'stock': int.tryParse(stockCtrl.text) ?? 0,
                'price': double.tryParse(priceCtrl.text) ?? 0.0,
                'createdAt': FieldValue.serverTimestamp(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  /// ✏️ Edit Item Dialog
  void _showEditDialog(BuildContext context, String id, Map<String, dynamic> data) {
    final nameCtrl = TextEditingController(text: data['name']);
    final categoryCtrl = TextEditingController(text: data['category']);
    final stockCtrl = TextEditingController(text: data['stock'].toString());
    final priceCtrl = TextEditingController(text: data['price'].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Item"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Item Name"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: "Category"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: "Stock Quantity"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: "Price (₹)"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('inventory').doc(id).update({
                'name': nameCtrl.text.trim(),
                'category': categoryCtrl.text.trim(),
                'stock': int.tryParse(stockCtrl.text) ?? 0,
                'price': double.tryParse(priceCtrl.text) ?? 0.0,
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  /// ⚠️ Confirm Delete Dialog
  void _confirmDelete(BuildContext context, String itemId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Item"),
        content: const Text("Are you sure you want to delete this item?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('inventory')
                  .doc(itemId)
                  .delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
