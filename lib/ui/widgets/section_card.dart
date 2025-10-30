import 'package:flutter/material.dart';
import '../../core/constants.dart';

/// 📋 SectionCard — reusable container for tables & content blocks
/// Used in dashboard for sections like "Recent Appointments", "Transactions", etc.
class SectionCard extends StatefulWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final double? height;

  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.height,
  });

  @override
  State<SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<SectionCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isHovered
                  ? Brand.primary.withOpacity(0.1)
                  : Colors.black12.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row (Title + Optional Actions)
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
            // Divider
            Container(
              height: 1,
              color: Brand.textSecondary.withOpacity(0.1),
            ),
            const SizedBox(height: 14),

            // Content
            SizedBox(
              height: widget.height ?? 300,
              width: double.infinity,
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}
