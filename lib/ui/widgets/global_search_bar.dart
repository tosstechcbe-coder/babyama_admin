import 'package:flutter/material.dart';
import 'package:babyama_admin/services/search_service.dart';

class GlobalSearchBar extends StatefulWidget {
  const GlobalSearchBar({super.key});

  @override
  State<GlobalSearchBar> createState() => _GlobalSearchBarState();
}

class _GlobalSearchBarState extends State<GlobalSearchBar> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  Map<String, List> _results = {};

  Future<void> _run() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    setState(() => _loading = true);
    try {
      final r = await SearchService.search(q.toLowerCase());
      setState(() => _results = r);
      // Show bottom sheet with results
      if (context.mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => _SearchResultsSheet(results: _results),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      child: TextField(
        controller: _ctrl,
        onSubmitted: (_) => _run(),
        decoration: InputDecoration(
          hintText: 'Search patients / appointments / invoices...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _loading
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)))
              : IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _run,
                ),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        ),
      ),
    );
  }
}

class _SearchResultsSheet extends StatelessWidget {
  final Map<String, List> results;
  const _SearchResultsSheet({required this.results});

  @override
  Widget build(BuildContext context) {
    final cats = results.keys.where((k) => results[k]?.isNotEmpty ?? false).toList();
    if (cats.isEmpty) {
      return const Padding(
      padding: EdgeInsets.all(24),
      child: Text('No matches found.'),
    );
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      minChildSize: .4,
      maxChildSize: .95,
      builder: (_, ctrl) {
        return Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          padding: const EdgeInsets.all(16),
          child: ListView(
            controller: ctrl,
            children: [
              const Text('Search Results', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              for (final k in cats) ...[
                Text(k.toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                ...results[k]!.map((doc) {
                  final m = doc.data() as Map<String, dynamic>;
                  final title = m['patientName'] ?? m['name'] ?? doc.id;
                  return ListTile(
                    title: Text(title),
                    subtitle: Text(k),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Simple navigation example
                      switch (k) {
                        case 'patients':
                          Navigator.pushNamed(context, '/patients', arguments: {'id': doc.id});
                          break;
                        case 'appointments':
                          Navigator.pushNamed(context, '/appointments', arguments: {'id': doc.id});
                          break;
                        case 'invoices':
                          Navigator.pushNamed(context, '/invoices', arguments: {'id': doc.id});
                          break;
                        case 'prescriptions':
                          Navigator.pushNamed(context, '/pharmacy', arguments: {'id': doc.id});
                          break;
                      }
                    },
                  );
                }),
                const SizedBox(height: 16),
              ]
            ],
          ),
        );
      },
    );
  }
}
