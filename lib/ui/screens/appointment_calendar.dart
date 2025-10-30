// lib/ui/screens/appointment_calendar.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';

class AppointmentCalendar extends StatefulWidget {
  const AppointmentCalendar({super.key});

  @override
  State<AppointmentCalendar> createState() => _AppointmentCalendarState();
}

class _AppointmentCalendarState extends State<AppointmentCalendar> {
  final Color primary = const Color(0xFF754E99);
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    final snapshot = await FirebaseFirestore.instance.collection('appointments').get();

    Map<DateTime, List<Map<String, dynamic>>> data = {};
    for (var doc in snapshot.docs) {
      final appt = doc.data();
      final ts = appt['date'];
      if (ts == null) continue;

      final date = (ts is Timestamp)
          ? DateTime(ts.toDate().year, ts.toDate().month, ts.toDate().day)
          : DateTime.parse(ts.toString());

      data.putIfAbsent(date, () => []);
      data[date]!.add({
        'id': doc.id,
        'patient': appt['patientName'] ?? 'Unknown',
        'doctor': appt['doctorName'] ?? 'N/A',
        'time': appt['time'] ?? '',
        'status': appt['status'] ?? 'booked',
      });
    }

    setState(() => _events = data);
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _events[date] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Appointment Calendar"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAppointments,
            tooltip: "Refresh appointments",
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _addAppointmentDialog,
            tooltip: "Add Appointment",
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendar(),
          const SizedBox(height: 10),
          Expanded(child: _buildAppointmentList()),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      focusedDay: _focusedDay,
      firstDay: DateTime(2020),
      lastDay: DateTime(2035),
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      onDaySelected: (selected, focused) {
        setState(() {
          _selectedDay = selected;
          _focusedDay = focused;
        });
      },
      calendarStyle: CalendarStyle(
        todayDecoration: BoxDecoration(
          color: primary.withOpacity(.25),
          shape: BoxShape.circle,
        ),
        selectedDecoration: BoxDecoration(
          color: primary,
          shape: BoxShape.circle,
        ),
        markerDecoration: BoxDecoration(
          color: primary,
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: HeaderStyle(
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.bold,
          color: primary,
        ),
        formatButtonVisible: false,
        leftChevronIcon: Icon(Icons.chevron_left, color: primary),
        rightChevronIcon: Icon(Icons.chevron_right, color: primary),
      ),
      eventLoader: _getEventsForDay,
    );
  }

  Widget _buildAppointmentList() {
    final selectedEvents = _getEventsForDay(_selectedDay ?? DateTime.now());
    if (selectedEvents.isEmpty) {
      return const Center(child: Text("No appointments on this date."));
    }

    return ListView.builder(
      itemCount: selectedEvents.length,
      itemBuilder: (context, index) {
        final appt = selectedEvents[index];
        final color = _statusColor(appt['status']);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: color, radius: 8),
            title: Text("${appt['patient']} → ${appt['doctor']}"),
            subtitle: Text("Time: ${appt['time']} • Status: ${appt['status']}"),
            trailing: IconButton(
              icon: const Icon(Icons.edit_calendar, color: Colors.blueAccent),
              onPressed: () => _editAppointmentDialog(appt),
            ),
          ),
        );
      },
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'booked':
        return Colors.orange;
      case 'consulted':
        return Colors.green;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  // 🔹 Quick Add Appointment
  void _addAppointmentDialog() {
    final patientCtrl = TextEditingController();
    final doctorCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    String status = 'booked';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Appointment"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _input(patientCtrl, 'Patient Name'),
              _input(doctorCtrl, 'Doctor Name'),
              _input(timeCtrl, 'Time'),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'booked', child: Text('Booked')),
                  DropdownMenuItem(value: 'consulted', child: Text('Consulted')),
                  DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                ],
                onChanged: (val) => status = val ?? 'booked',
                decoration: const InputDecoration(labelText: 'Status'),
              ),
            ],
          ),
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
                'status': status,
                'date': _selectedDay ?? DateTime.now(),
                'createdAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
              _fetchAppointments();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // 🔹 Edit / Reschedule
  void _editAppointmentDialog(Map<String, dynamic> appt) {
    final timeCtrl = TextEditingController(text: appt['time']);
    String status = appt['status'] ?? 'booked';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Appointment"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _input(timeCtrl, 'Time'),
            DropdownButtonFormField<String>(
              initialValue: status,
              items: const [
                DropdownMenuItem(value: 'booked', child: Text('Booked')),
                DropdownMenuItem(value: 'consulted', child: Text('Consulted')),
                DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
              ],
              onChanged: (val) => status = val ?? 'booked',
              decoration: const InputDecoration(labelText: 'Status'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('appointments')
                  .doc(appt['id'])
                  .update({
                'time': timeCtrl.text,
                'status': status,
              });
              Navigator.pop(context);
              _fetchAppointments();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String label) => Padding(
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
