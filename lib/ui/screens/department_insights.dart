import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DepartmentInsights extends StatelessWidget {
  const DepartmentInsights({super.key, required Color primary});

  @override
  Widget build(BuildContext context) {
    final departments = [
      {'name': 'Paediatrics', 'value': 40.0},
      {'name': 'Physiotherapy', 'value': 25.0},
      {'name': 'Dental', 'value': 15.0},
      {'name': 'Gynaecology', 'value': 20.0},
    ];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Department-wise Performance",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: departments
                      .map(
                        (dept) => PieChartSectionData(
                          value: dept['value'] as double,
                          title: dept['name'] as String,
                          radius: 90,
                          titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                        ),
                      )
                      .toList(),
                  centerSpaceRadius: 0,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
