import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  String _filterStatus = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background,
      appBar: AppBar(
        title: const Text(
          "📅 Manage Appointments",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Brand.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add_circle_outline, color: Brand.primary),
            label: const Text(
              "Add Appointment",
              style: TextStyle(color: Brand.primary),
            ),
            onPressed: () => _openAppointmentDialog(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFilters(),
            const SizedBox(height: 16),
            Expanded(child: _buildAppointmentTable()),
          ],
        ),
      ),
    );
  }

  /// 🔍 Filters and search bar
  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by patient or doctor name...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
          ),
        ),
        const SizedBox(width: 12),
        DropdownButton<String>(
          value: _filterStatus,
          items: const [
            DropdownMenuItem(value: 'All', child: Text('All')),
            DropdownMenuItem(value: 'booked', child: Text('Booked')),
            DropdownMenuItem(value: 'checked_in', child: Text('Checked-In')),
            DropdownMenuItem(value: 'checked_out', child: Text('Checked-Out')),
          ],
          onChanged: (v) => setState(() => _filterStatus = v!),
        ),
      ],
    );
  }

  /// 🧾 Table showing live appointment data
  Widget _buildAppointmentTable() {
    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .orderBy('date', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(child: Text("No appointments found."));
        }

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final patient = (data['patientName'] ?? '').toLowerCase();
          final doctor = (data['doctorName'] ?? '').toLowerCase();
          final status = (data['status'] ?? 'booked').toLowerCase();

          final matchesSearch = _searchQuery.isEmpty ||
              patient.contains(_searchQuery) ||
              doctor.contains(_searchQuery);
          final matchesStatus =
              _filterStatus == 'All' || status == _filterStatus.toLowerCase();

          return matchesSearch && matchesStatus;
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
                DataColumn(label: Text("Patient")),
                DataColumn(label: Text("Doctor")),
                DataColumn(label: Text("Department")),
                DataColumn(label: Text("Date")),
                DataColumn(label: Text("Time")),
                DataColumn(label: Text("Status")),
                DataColumn(label: Text("Actions")),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final date = (data['date'] as Timestamp?)?.toDate();

                return DataRow(cells: [
                  DataCell(Text(data['patientName'] ?? '-')),
                  DataCell(Text(data['doctorName'] ?? '-')),
                  DataCell(Text(data['department'] ?? '-')),
                  DataCell(Text(date != null
                      ? "${date.day}/${date.month}/${date.year}"
                      : '-')),
                  DataCell(Text(data['time'] ?? '-')),
                  DataCell(Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(data['status']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    
                    child: Text(
                      data['status'] ?? 'booked',
                      style: TextStyle(
                        color: _getStatusColor(data['status']),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )),
                  DataCell(Row(
                    children: [
                      IconButton(
                        tooltip: "Edit Appointment",
                        icon: const Icon(Icons.edit,
                            color: Brand.primary, size: 20),
                        onPressed: () => _openAppointmentDialog(existing: {
                          'id': doc.id,
                          ...data,
                        }),
                      ),
                      IconButton(
                        tooltip: "Delete Appointment",
                        icon: const Icon(Icons.delete_outline,
                            color: Brand.error, size: 20),
                        onPressed: () => _confirmDelete(context, doc.id),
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

  /// 🟢 Status color helper
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'checked_in':
        return Colors.blue;
      case 'checked_out':
        return Colors.green;
      case 'cancelled':
        return Brand.error;
      default:
        return Brand.warning;
    }
  }
Widget _buildLegendDot(Color color, String label) {
  return Row(
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color.withOpacity(0.7),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
    ],
  );
}

  /// ⚠️ Confirm delete dialog
  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Appointment"),
        content: const Text(
            "Are you sure you want to delete this appointment? This action cannot be undone."),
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
                  .collection('appointments')
                  .doc(id)
                  .delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  /// ➕ Add / Edit Appointment Dialog
  void _openAppointmentDialog({Map<String, dynamic>? existing}) {
  final formKey = GlobalKey<FormState>();
  final patientCtrl =
      TextEditingController(text: existing?['patientName'] ?? '');
  final timeCtrl = TextEditingController(text: existing?['time'] ?? '');
  String department = existing?['department'] ?? '';
  String doctor = existing?['doctorName'] ?? '';
  String status = existing?['status'] ?? 'booked';
  DateTime selectedDate = existing?['date'] != null
      ? (existing!['date'] as Timestamp).toDate()
      : DateTime.now();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(existing == null ? "Add Appointment" : "Edit Appointment"),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🧍 Patient name
                TextFormField(
                  controller: patientCtrl,
                  decoration: const InputDecoration(labelText: "Patient Name"),
                  validator: (v) =>
                      v == null || v.isEmpty ? "Enter patient name" : null,
                ),
                const SizedBox(height: 10),

                // 🏥 Department Dropdown
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('departments')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    final docs = snapshot.data!.docs;
                    final deptNames = docs
                        .map((d) => d['name']?.toString() ?? '')
                        .where((name) => name.isNotEmpty)
                        .toList();

                    return DropdownButtonFormField<String>(
                      initialValue: department.isNotEmpty ? department : null,
                      decoration:
                          const InputDecoration(labelText: "Select Department"),
                      items: deptNames
                          .map((d) => DropdownMenuItem<String>(
                                value: d,
                                child: Text(d),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => department = v ?? ''),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Select department" : null,
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 🩺 Doctor Dropdown (filtered by department)
                StreamBuilder<QuerySnapshot>(
                  stream: department.isEmpty
                      ? FirebaseFirestore.instance
                          .collection('users')
                          .where('role', isEqualTo: 'doctor')
                          .snapshots()
                      : FirebaseFirestore.instance
                          .collection('users')
                          .where('role', isEqualTo: 'doctor')
                          .where('department', isEqualTo: department)
                          .snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const LinearProgressIndicator();
                    }
                    final docs = snap.data!.docs;
                    if (docs.isEmpty) {
                      return const Text("No doctors available for this department");
                    }

                    return DropdownButtonFormField<String>(
                      initialValue: doctor.isNotEmpty ? doctor : null,
                      decoration:
                          const InputDecoration(labelText: "Select Doctor"),
                      items: docs
                          .map((d) => DropdownMenuItem<String>(
                                value: (d['name'] ?? '') as String,
                                child: Text((d['name'] ?? '') as String),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => doctor = v ?? ''),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Select doctor" : null,
                    );
                  },
                ),
                const SizedBox(height: 10),

                // ⏰ Time input
                TextFormField(
                  controller: timeCtrl,
                  decoration:
                      const InputDecoration(labelText: "Time (e.g. 10:30AM)"),
                  validator: (v) =>
                      v == null || v.isEmpty ? "Enter time" : null,
                ),
                const SizedBox(height: 10),

                // 📅 Date picker
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      "Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
                  trailing: const Icon(Icons.calendar_today, size: 20),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => selectedDate = picked);
                  },
                ),
                // 🕒 Doctor Availability Slots
if (doctor.isNotEmpty)
  StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('appointments')
        .where('doctorName', isEqualTo: doctor)
        .where(
          'date',
          isEqualTo: Timestamp.fromDate(DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
          )),
        )
        .snapshots(),
    builder: (context, snap) {
      if (!snap.hasData) {
        return const Padding(
          padding: EdgeInsets.all(8),
          child: LinearProgressIndicator(),
        );
      }

      final bookedTimes = snap.data!.docs
          .map((d) => d['time']?.toString().toLowerCase())
          .where((t) => t != null)
          .toSet();

      final allSlots = [
        '9:00 AM',
        '9:30 AM',
        '10:00 AM',
        '10:30 AM',
        '11:00 AM',
        '11:30 AM',
        '12:00 PM',
        '12:30 PM',
        '1:00 PM',
        '1:30 PM',
        '2:00 PM',
        '2:30 PM',
        '3:00 PM',
        '3:30 PM',
        '4:00 PM',
        '4:30 PM',
        '5:00 PM',
        '5:30 PM',
        '6:00 PM',
      ];

      return Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Doctor Availability:",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),

      // 🟢🔴🔵 Color Legend
      Row(
        children: [
          _buildLegendDot(Colors.green, "Available"),
          const SizedBox(width: 12),
          _buildLegendDot(Colors.red, "Booked"),
          const SizedBox(width: 12),
          _buildLegendDot(Brand.primary, "Selected"),
        ],
      ),
      const SizedBox(height: 10),

            LayoutBuilder(
  builder: (context, constraints) {
    // Determine how many items per row based on available width
    final crossAxisCount = (constraints.maxWidth / 120).floor().clamp(2, 5);

    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.8,
      children: allSlots.map((slot) {
        final isBooked = bookedTimes.contains(slot.toLowerCase());
        final isSelected =
            timeCtrl.text.trim().toLowerCase() == slot.toLowerCase();

        return MouseRegion(
  cursor: isBooked ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
  child: AnimatedScale(
    scale: isSelected ? 1.05 : 1.0,
    duration: const Duration(milliseconds: 150),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      splashColor: Brand.primary.withOpacity(0.2),
      highlightColor: Colors.transparent,
      onTap: isBooked
          ? null
          : () => setState(() {
                timeCtrl.text = slot;
              }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isBooked
              ? Colors.red.withOpacity(0.15)
              : (isSelected
                  ? Brand.primary.withOpacity(0.15)
                  : Colors.green.withOpacity(0.1)),
          border: Border.all(
            color: isBooked
                ? Colors.red
                : (isSelected ? Brand.primary : Colors.greenAccent),
            width: isSelected ? 1.8 : 1.2,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Brand.primary.withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: Text(
          slot,
          style: TextStyle(
            color: isBooked
                ? Colors.red
                : (isSelected ? Brand.primary : Colors.green[700]),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  ),
);

      }).toList(),
    );
  },
),
          ],
        ),
      );
    },
  ),


                // 🟡 Status
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: "Status"),
                  items: const [
                    DropdownMenuItem(value: "booked", child: Text("Booked")),
                    DropdownMenuItem(
                        value: "checked_in", child: Text("Checked In")),
                    DropdownMenuItem(
                        value: "checked_out", child: Text("Checked Out")),
                  ],
                  onChanged: (v) => status = v ?? 'booked',
                ),
              ],
            ),
          ),
        ),

        // 💾 Save Button (with doctor availability validation)
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Brand.primary,
                foregroundColor: Colors.white),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final data = {
                'patientName': patientCtrl.text.trim(),
                'doctorName': doctor.trim(),
                'department': department.trim(),
                'time': timeCtrl.text.trim(),
                'date': Timestamp.fromDate(selectedDate),
                'status': status,
                'updatedAt': FieldValue.serverTimestamp(),
              };

              final ref =
                  FirebaseFirestore.instance.collection('appointments');

              // 🟡 Doctor availability validation
              final existingAppointment = await ref
                  .where('doctorName', isEqualTo: doctor)
                  .where(
                    'date',
                    isEqualTo: Timestamp.fromDate(DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                    )),
                  )
                  .where('time', isEqualTo: timeCtrl.text.trim())
                  .get();

              final hasConflict = existingAppointment.docs.any((doc) {
                if (existing != null && doc.id == existing['id']) return false;
                return true;
              });

              if (hasConflict) {
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Doctor Unavailable"),
                      content: Text(
                          "Dr. $doctor already has an appointment at ${timeCtrl.text.trim()} on ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("OK"),
                        ),
                      ],
                    ),
                  );
                }
                return;
              }

              // ✅ Save or update
              if (existing == null) {
                await ref.add({
                  ...data,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              } else {
                await ref.doc(existing['id']).update(data);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      );
    },
  );
}
}
