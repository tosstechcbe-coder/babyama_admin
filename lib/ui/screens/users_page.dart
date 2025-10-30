import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import 'create_user_dialog.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  String _searchQuery = '';
  String _selectedRole = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background,
      appBar: AppBar(
        title: const Text(
          "👥 User Management",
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
            label: const Text("Add User", style: TextStyle(color: Brand.primary)),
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
            _buildFilters(),
            const SizedBox(height: 16),
            Expanded(child: _buildUsersTable()),
          ],
        ),
      ),
    );
  }

  /// 🔍 Search + Filter row
  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by name or email...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value.toLowerCase());
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _selectedRole,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All Roles')),
              DropdownMenuItem(value: 'Admin', child: Text('Admin')),
              DropdownMenuItem(value: 'Receptionist', child: Text('Receptionist')),
              DropdownMenuItem(value: 'Doctor', child: Text('Doctor')),
              DropdownMenuItem(value: 'Pharmacist', child: Text('Pharmacist')),
            ],
            onChanged: (v) => setState(() => _selectedRole = v!),
          ),
        ),
      ],
    );
  }

  /// 🧾 Firestore Table
  Widget _buildUsersTable() {
    final stream = FirebaseFirestore.instance
        .collection('users')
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
          return const Center(child: Text("No users found."));
        }

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toLowerCase();
          final email = (data['email'] ?? '').toLowerCase();
          final role = (data['role'] ?? '').toLowerCase();
          return (_searchQuery.isEmpty ||
                  name.contains(_searchQuery) ||
                  email.contains(_searchQuery)) &&
              (_selectedRole == 'All' ||
                  role == _selectedRole.toLowerCase());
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
                DataColumn(label: Text("Role")),
                DataColumn(label: Text("Phone")),
                DataColumn(label: Text("Created On")),
                DataColumn(label: Text("Actions")),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final date = (data['createdAt'] as Timestamp?)?.toDate();
                final formattedDate =
                    date != null ? DateFormat('dd MMM yyyy').format(date) : '-';

                return DataRow(cells: [
                  DataCell(Text(data['name'] ?? '-')),
                  DataCell(Text(data['email'] ?? '-')),
                  DataCell(Text(data['role'] ?? '-')),
                  DataCell(Text(data['phone'] ?? '-')),
                  DataCell(Text(formattedDate)),
                  DataCell(Row(
                    children: [
                      IconButton(
                        tooltip: "Edit User",
                        icon: const Icon(Icons.edit,
                            color: Brand.primary, size: 20),
                        onPressed: () =>
                            _showEditDialog(context, doc.id, data),
                      ),
                      IconButton(
                        tooltip: "Delete User",
                        icon: const Icon(Icons.delete_outline,
                            color: Brand.error, size: 20),
                        onPressed: () =>
                            _confirmDelete(context, doc.id),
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

  /// ✏️ Edit User Dialog
  void _showEditDialog(BuildContext context, String id, Map<String, dynamic> data) {
    final nameCtrl = TextEditingController(text: data['name']);
    final emailCtrl = TextEditingController(text: data['email']);
    final phoneCtrl = TextEditingController(text: data['phone']);
    String role = (data['role'] ?? 'Receptionist');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit User"),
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
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: "Phone"),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: "Role"),
                items: const [
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  DropdownMenuItem(
                      value: 'Receptionist', child: Text('Receptionist')),
                  DropdownMenuItem(value: 'Doctor', child: Text('Doctor')),
                  DropdownMenuItem(value: 'Pharmacist', child: Text('Pharmacist')),
                ],
                onChanged: (v) => role = v!,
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
                'phone': phoneCtrl.text.trim(),
                'role': role,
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
        title: const Text("Delete User"),
        content: const Text(
            "Are you sure you want to delete this user? This action cannot be undone."),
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
