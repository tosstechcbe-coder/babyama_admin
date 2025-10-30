// ignore_for_file: unnecessary_null_comparison
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';

// Custom widgets
import '../widgets/summary_card.dart';
import '../widgets/chart_card.dart';
import '../widgets/section_card.dart';

// Pages
// ignore: unused_import
import 'appointments_page.dart';
// ignore: unused_import
import 'users_page.dart';
// ignore: unused_import
import 'doctors_page.dart';
// ignore: unused_import
import 'inventory_page.dart';
// ignore: unused_import
import 'billing_page.dart';
// ignore: unused_import
import 'settings_page.dart';
import 'create_user_dialog.dart';
import 'appointment_calendar.dart';

// Theme constants
import '../../core/constants.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  final Color primary = Brand.primary;
  final Color background = Brand.background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏥 Header Greeting
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "👋 Welcome, Admin!",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Brand.textPrimary,
                    ),
                  ),

                  // ✅ ADD BUTTON WITH DROPDOWN MENU
                  PopupMenuButton<String>(
                    tooltip: "Quick Add",
                    icon: const Icon(
                      Icons.add_circle_outline,
                      size: 28,
                      color: Brand.primary,
                    ),
                    onSelected: (value) {
                      if (value == 'user') {
                        showDialog(
                          context: context,
                          builder: (_) => const CreateUserDialog(),
                        );
                      } else if (value == 'appointment') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AppointmentCalendar(),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'user',
                        child: Row(
                          children: [
                            Icon(Icons.person_add_alt, color: Brand.primary),
                            SizedBox(width: 8),
                            Text('Add User'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'appointment',
                        child: Row(
                          children: [
                            Icon(Icons.event_available, color: Brand.primary),
                            SizedBox(width: 8),
                            Text('Add Appointment'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 📊 Top Summary Cards
            Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                _buildSummary(
                  "Total Patients",
                  "patients",
                  Icons.people_alt,
                  onTap: () => context.go('/patients'),
                ),
                _buildSummary(
                  "Today's Appointments",
                  "appointments",
                  Icons.calendar_today,
                  onTap: () => context.go('/appointments'),
                ),
                _buildSummary(
                  "Today's Revenue",
                  "invoices",
                  Icons.payments,
                  onTap: () => context.go('/billing'),
                ),
                _buildSummary(
                  "Active Doctors",
                  "doctors",
                  Icons.medical_services,
                  onTap: () => context.go('/doctors'),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // 📈 Charts Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ChartCard(
                    title: "Revenue Forecast (7 Days)",
                    chart: _revenueLineChart(),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: ChartCard(
                    title: "Department-wise Performance",
                    chart: _departmentPieChart(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // 📋 Tables Section
            SectionCard(
              title: "Today's Appointments",
              actions: [
                IconButton(
                  onPressed: () => context.go('/appointments'),
                  icon: const Icon(Icons.open_in_new, color: Brand.textSecondary),
                ),
              ],
              child: _appointmentsTable(),
            ),
            const SizedBox(height: 20),
            SectionCard(
              title: "Recent Transactions",
              actions: [
                IconButton(
                  onPressed: () => context.go('/billing'),
                  icon: const Icon(Icons.open_in_new, color: Brand.textSecondary),
                ),
              ],
              child: _transactionsTable(),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 KPI Card Builder
  Widget _buildSummary(String title, String collection, IconData icon,
      {VoidCallback? onTap}) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snap) {
        final count = snap.hasData ? snap.data!.docs.length : 0;
        return SummaryCard(
          title: title,
          value: count.toString(),
          icon: icon,
          color: Brand.primary,
          onTap: onTap,
        );
      },
    );
  }

  // 📊 Line Chart (Revenue)
  Widget _revenueLineChart() {
    return LineChart(
      LineChartData(
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, meta) {
                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    days[value.toInt() % 7],
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: Brand.primary,
            barWidth: 3,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [Brand.primary.withOpacity(0.3), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            spots: const [
              FlSpot(0, 10),
              FlSpot(1, 8),
              FlSpot(2, 12),
              FlSpot(3, 14),
              FlSpot(4, 9),
              FlSpot(5, 13),
              FlSpot(6, 11),
            ],
          ),
        ],
      ),
    );
  }

  // 🍩 Pie Chart (Departments)
  Widget _departmentPieChart() {
    final sections = [
      PieChartSectionData(
        color: Brand.primary,
        value: 30,
        title: 'Paediatrics',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        color: Brand.accent,
        value: 25,
        title: 'Dental',
        radius: 55,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        color: Brand.success,
        value: 20,
        title: 'Gynaecology',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        color: Brand.warning,
        value: 25,
        title: 'Physiotherapy',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    ];

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 3,
      ),
    );
  }

  // 🩺 Today's Appointments Table
  Widget _appointmentsTable() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThan: end)
        .snapshots();

    return StreamBuilder(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(child: Text("No Appointments Today"));
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("Patient")),
              DataColumn(label: Text("Doctor")),
              DataColumn(label: Text("Time")),
              DataColumn(label: Text("Status")),
            ],
            rows: docs.map((doc) {
              final data = doc.data();
              return DataRow(
                cells: [
                  DataCell(Text(data['patientName'] ?? '-')),
                  DataCell(Text(data['doctorName'] ?? '-')),
                  DataCell(Text(data['time'] ?? '-')),
                  DataCell(
                    Text(
                      data['status'] ?? 'booked',
                      style: TextStyle(
                        color: data['status'] == 'completed'
                            ? Brand.success
                            : Brand.warning,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // 💰 Transactions Table
  Widget _transactionsTable() {
    final stream = FirebaseFirestore.instance
        .collection('invoices')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();

    return StreamBuilder(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(child: Text("No Transactions"));
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("Invoice ID")),
              DataColumn(label: Text("Patient")),
              DataColumn(label: Text("Amount")),
              DataColumn(label: Text("Mode")),
              DataColumn(label: Text("Date")),
            ],
            rows: docs.map((d) {
              final m = d.data();
              return DataRow(cells: [
                DataCell(Text(d.id.substring(0, 8))),
                DataCell(Text(m['patientName'] ?? '-')),
                DataCell(Text("₹${m['amount'] ?? '0'}")),
                DataCell(Text(m['mode'] ?? 'Cash')),
                DataCell(Text(
                  (m['date'] as Timestamp?)?.toDate().toString().split(' ').first ?? '-',
                )),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }
}