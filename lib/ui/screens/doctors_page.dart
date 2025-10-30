import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import 'create_user_dialog.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background,
      appBar: AppBar(
        title: const Text(
          "🩺 Manage Doctors",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Brand.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.person_add_alt_1, color: Brand.primary),
            label: const Text("Add Doctor",
                style: TextStyle(color: Brand.primary)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const CreateUserDialog(),
              );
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
            Expanded(child: _buildDoctorsTable()),
          ],
        ),
      ),
    );
  }

  /// 🔍 Search bar for filtering doctors
  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search by name, email, or department...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value.toLowerCase());
      },
    );
  }

  /// 🧾 Table for all doctors (live Firestore)
  Widget _buildDoctorsTable() {
    final stream = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'doctor')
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
            child: Text("No doctors found. Click ‘Add Doctor’ to create one."),
          );
        }

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toLowerCase();
          final email = (data['email'] ?? '').toLowerCase();
          final dept = (data['department'] ?? '').toLowerCase();
          return _searchQuery.isEmpty ||
              name.contains(_searchQuery) ||
              email.contains(_searchQuery) ||
              dept.contains(_searchQuery);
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
                DataColumn(label: Text("Name")),
                DataColumn(label: Text("Email")),
                DataColumn(label: Text("Department")),
                DataColumn(label: Text("Phone")),
                DataColumn(label: Text("Available")),
                DataColumn(label: Text("Actions")),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final available = data['available'] ?? false;

                return DataRow(cells: [
                  DataCell(Text(data['name'] ?? '-')),
                  DataCell(Text(data['email'] ?? '-')),
                  DataCell(Text(data['department'] ?? '-')),
                  DataCell(Text(data['phone'] ?? '-')),
                  DataCell(
                    Switch(
                      value: available,
                      activeThumbColor: Brand.primary,
                      onChanged: (val) {
                        FirebaseFirestore.instance
                            .collection('users')
                            .doc(doc.id)
                            .update({'available': val});
                      },
                    ),
                  ),
                  DataCell(Row(
                    children: [
                      IconButton(
                        tooltip: "Edit Doctor",
                        icon: const Icon(Icons.edit,
                            size: 20, color: Brand.primary),
                        onPressed: () {
                          _showEditDialog(context, doc.id, data);
                        },
                      ),
                      IconButton(
                        tooltip: "Delete Doctor",
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: Brand.error),
                        onPressed: () {
                          _confirmDelete(context, doc.id);
                        },
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  /// ✏️ Edit Doctor Dialog
  void _showEditDialog(BuildContext context, String id, Map<String, dynamic> data) {
    final nameCtrl = TextEditingController(text: data['name']);
    final emailCtrl = TextEditingController(text: data['email']);
    final deptCtrl = TextEditingController(text: data['department']);
    final phoneCtrl = TextEditingController(text: data['phone']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Doctor"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: "Department"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: "Phone"),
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
              await FirebaseFirestore.instance.collection('users').doc(id).update({
                'name': nameCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'department': deptCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  /// ⚠️ Confirm delete dialog
  void _confirmDelete(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Doctor"),
        content: const Text(
            "Are you sure you want to delete this doctor? This action cannot be undone."),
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
                  .collection('users')
                  .doc(userId)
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
