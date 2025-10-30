import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/export_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final Color primary = const Color(0xFF754E99);
  DateTimeRange? dateRange;
  String selectedCollection = 'appointments';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Export & Reports"),
        backgroundColor: Colors.white,
        foregroundColor: primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Collection", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              initialValue: selectedCollection,
              items: const [
                DropdownMenuItem(value: 'appointments', child: Text('Appointments')),
                DropdownMenuItem(value: 'patients', child: Text('Patients')),
                DropdownMenuItem(value: 'invoices', child: Text('Invoices')),
              ],
              onChanged: (v) => setState(() => selectedCollection = v!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            _buildDateRangePicker(context),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _exportButton("Export CSV", Icons.file_download, _exportCSV),
                _exportButton("Export PDF", Icons.picture_as_pdf, _exportPDF),
              ],
            ),
            const SizedBox(height: 24),
            if (isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }

  Widget _exportButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      onPressed: isLoading ? null : onPressed,
    );
  }

  Widget _buildDateRangePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Select Date Range", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_month),
          label: Text(dateRange == null
              ? "Choose Range"
              : "${DateFormat('dd MMM').format(dateRange!.start)} → ${DateFormat('dd MMM').format(dateRange!.end)}"),
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2023),
              lastDate: DateTime(2030),
              currentDate: DateTime.now(),
            );
            if (picked != null) setState(() => dateRange = picked);
          },
        ),
      ],
    );
  }

  Future<void> _exportCSV() async {
    setState(() => isLoading = true);
    await ExportHelper.exportCollectionToCSV(selectedCollection);
    setState(() => isLoading = false);
  }

  Future<void> _exportPDF() async {
    if (dateRange == null) return;
    setState(() => isLoading = true);

    final data = await ExportHelper.fetchDataByDate(
      collection: selectedCollection,
      start: dateRange!.start,
      end: dateRange!.end,
    );

    if (data.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("No data found in selected range")));
    } else {
      await ExportHelper.exportToPDF(title: selectedCollection, data: data);
    }
    setState(() => isLoading = false);
  }
}
