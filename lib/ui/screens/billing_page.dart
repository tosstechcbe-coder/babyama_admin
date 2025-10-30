import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import 'invoice_details.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  String _selectedMode = 'All';
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.background,
      appBar: AppBar(
        title: const Text(
          "💸 Billing & Invoices",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Brand.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFilters(),
            const SizedBox(height: 16),
            Expanded(child: _buildInvoicesTable()),
          ],
        ),
      ),
    );
  }

  /// 🔍 Filters row (search, mode, date)
  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by patient or doctor name...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _selectedMode,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All')),
              DropdownMenuItem(value: 'Cash', child: Text('Cash')),
              DropdownMenuItem(value: 'Card', child: Text('Card')),
              DropdownMenuItem(value: 'UPI', child: Text('UPI')),
            ],
            onChanged: (v) => setState(() => _selectedMode = v!),
          ),
        ),
        const SizedBox(width: 12),
        _buildDatePicker(context, "From", true),
        const SizedBox(width: 8),
        _buildDatePicker(context, "To", false),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context, String label, bool isStart) {
    final date = isStart ? _startDate : _endDate;
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2023),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            if (isStart) {
              _startDate = picked;
            } else {
              _endDate = picked;
            }
          });
        }
      },
      child: Container(
        height: 50,
        width: 130,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Text(
          date != null ? DateFormat('dd MMM').format(date) : label,
          style: TextStyle(
            color: date != null ? Brand.textPrimary : Colors.grey,
          ),
        ),
      ),
    );
  }

  /// 📄 Firestore Table View
  Widget _buildInvoicesTable() {
    final stream = FirebaseFirestore.instance
        .collection('invoices')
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
            child: Text("No invoices found."),
          );
        }

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final patient = (data['patientName'] ?? '').toLowerCase();
          final doctor = (data['doctorName'] ?? '').toLowerCase();
          final mode = (data['mode'] ?? 'Cash').toLowerCase();
          final date = (data['createdAt'] as Timestamp?)?.toDate();

          final matchesSearch = _searchQuery.isEmpty ||
              patient.contains(_searchQuery) ||
              doctor.contains(_searchQuery);
          final matchesMode =
              _selectedMode == 'All' || mode == _selectedMode.toLowerCase();
          final matchesDate = (_startDate == null ||
                  (date?.isAfter(_startDate!.subtract(const Duration(days: 1))) ?? true)) &&
              (_endDate == null ||
                  (date?.isBefore(_endDate!.add(const Duration(days: 1))) ?? true));

          return matchesSearch && matchesMode && matchesDate;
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
                DataColumn(label: Text("Invoice ID")),
                DataColumn(label: Text("Patient")),
                DataColumn(label: Text("Doctor")),
                DataColumn(label: Text("Amount")),
                DataColumn(label: Text("Mode")),
                DataColumn(label: Text("Date")),
                DataColumn(label: Text("Status")),
                DataColumn(label: Text("Actions")),
              ],
              rows: filteredDocs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final date = (data['createdAt'] as Timestamp?)?.toDate();
                final formattedDate = date != null
                    ? DateFormat('dd MMM yyyy').format(date)
                    : '-';

                return DataRow(cells: [
                  DataCell(Text(doc.id.substring(0, 8))),
                  DataCell(Text(data['patientName'] ?? '-')),
                  DataCell(Text(data['doctorName'] ?? '-')),
                  DataCell(Text('₹${data['amount'] ?? 0}')),
                  DataCell(Text(data['mode'] ?? 'Cash')),
                  DataCell(Text(formattedDate)),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(data['status']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      data['status'] ?? 'Paid',
                      style: TextStyle(
                        color: _getStatusColor(data['status']),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )),
                  DataCell(Row(
                    children: [
                      IconButton(
                        tooltip: "View / Download PDF",
                        icon: const Icon(Icons.picture_as_pdf_outlined,
                            color: Brand.primary, size: 20),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InvoiceDetails(
                                invoiceData: data,
                                invoiceId: doc.id,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: "Delete Invoice",
                        icon: const Icon(Icons.delete_outline,
                            color: Brand.error, size: 20),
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

  /// 🎨 Status color helper
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Brand.warning;
      case 'failed':
        return Brand.error;
      default:
        return Brand.success;
    }
  }

  /// ⚠️ Confirm delete
  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Invoice"),
        content: const Text("Are you sure you want to delete this invoice?"),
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
                  .collection('invoices')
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
}
