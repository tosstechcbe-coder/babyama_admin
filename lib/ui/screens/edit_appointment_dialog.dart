import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class EditAppointmentDialog extends StatefulWidget {
  final Map<String, dynamic>? appointment; // null = new appointment

  const EditAppointmentDialog({super.key, this.appointment});

  @override
  State<EditAppointmentDialog> createState() => _EditAppointmentDialogState();
}

class _EditAppointmentDialogState extends State<EditAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _patientCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();

  String? _doctorId;
  String? _doctorName;
  String _status = "booked";
  bool _saving = false;

  List<Map<String, dynamic>> doctors = [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    if (widget.appointment != null) {
      final appt = widget.appointment!;
      _patientCtrl.text = appt['patientName'] ?? '';
      _dateCtrl.text = appt['date'] ?? '';
      _timeCtrl.text = appt['time'] ?? '';
      _doctorId = appt['doctorId'];
      _doctorName = appt['doctorName'];
      _status = appt['status'] ?? 'booked';
    }
  }

  Future<void> _loadDoctors() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'doctor')
        .get();
    setState(() {
      doctors = snap.docs
          .map((e) => {
                'id': e.id,
                'name': e['name'],
                'email': e['email'],
              })
          .toList();
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
      initialDate: now,
    );
    if (picked != null) {
      _dateCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      _timeCtrl.text = picked.format(context);
    }
  }

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_doctorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a doctor")),
      );
      return;
    }

    setState(() => _saving = true);

    final data = {
      'patientName': _patientCtrl.text.trim(),
      'doctorId': _doctorId,
      'doctorName': _doctorName,
      'date': _dateCtrl.text.trim(),
      'time': _timeCtrl.text.trim(),
      'status': _status,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final ref = FirebaseFirestore.instance.collection('appointments');

    if (widget.appointment == null) {
      await ref.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.doc(widget.appointment!['id']).update(data);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.appointment == null ? "Add Appointment" : "Edit Appointment",
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: _saving
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _patientCtrl,
                      decoration: const InputDecoration(labelText: "Patient Name"),
                      validator: (v) =>
                          v!.trim().isEmpty ? "Enter patient name" : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _doctorId,
                      decoration: const InputDecoration(labelText: "Doctor"),
                      items: doctors
                          .map((d) => DropdownMenuItem<String>(
                                value: d['id'],
                                child: Text(d['name']),
                              ))
                          .toList(),
                      onChanged: (val) {
                        final doc =
                            doctors.firstWhere((d) => d['id'] == val);
                        setState(() {
                          _doctorId = val;
                          _doctorName = doc['name'];
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _dateCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: "Date",
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: _pickDate,
                        ),
                      ),
                      validator: (v) =>
                          v!.trim().isEmpty ? "Select appointment date" : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _timeCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: "Time",
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.access_time_outlined),
                          onPressed: _pickTime,
                        ),
                      ),
                      validator: (v) =>
                          v!.trim().isEmpty ? "Select appointment time" : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: "Status"),
                      items: const [
                        DropdownMenuItem(value: "booked", child: Text("Booked")),
                        DropdownMenuItem(
                            value: "checked_in", child: Text("Checked In")),
                        DropdownMenuItem(
                            value: "checked_out", child: Text("Checked Out")),
                      ],
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                  ],
                ),
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _saveAppointment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7B61FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text("Save", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
