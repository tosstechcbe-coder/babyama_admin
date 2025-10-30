import 'package:flutter/material.dart';
import '../../core/constants.dart';

/// 📊 ChartCard — Reusable container for chart sections
/// Used for "Revenue Forecast", "Department Performance", etc.
class ChartCard extends StatefulWidget {
  final String title;
  final Widget chart;
  final List<Widget>? actions;

  const ChartCard({
    super.key,
    required this.title,
    required this.chart,
    this.actions,
  });

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isHovered
                  ? Brand.primary.withOpacity(0.15)
                  : Colors.black12.withOpacity(.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Brand.textPrimary,
                  ),
                ),
                if (widget.actions != null)
                  Row(children: widget.actions!),
              ],
            ),
            const SizedBox(height: 12),

            // 🔹 Chart Content
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: isHovered ? 1.0 : 0.95,
              child: SizedBox(
                height: 280,
                child: widget.chart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
