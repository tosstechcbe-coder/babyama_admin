import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/theme_provider.dart';
import '../widgets/global_search_bar.dart';

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final Color primary = const Color(0xFF7B61FF);
  int _selectedIndex = 0;

  final List<_NavItem> navItems = [
    _NavItem('Dashboard', Icons.dashboard, '/'),
    _NavItem('Appointments', Icons.calendar_today, '/appointments'),
    _NavItem('Users', Icons.people_alt, '/users'),
    _NavItem('Doctors', Icons.medical_services, '/doctors'),
    _NavItem('Inventory', Icons.inventory, '/inventory'),
    _NavItem('Billing', Icons.receipt_long, '/billing'),
    _NavItem('Settings', Icons.settings, '/settings'),
  ];

  void _onNavTap(int index, BuildContext context) {
    setState(() => _selectedIndex = index);
    context.go(navItems[index].route);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Corrected provider name
    final themeNotifier = ref.watch(themeModeProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final bool isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : const Color(0xFFFAFAFB),
      body: Row(
        children: [
          /// 🟣 SIDEBAR
          Container(
            width: 250,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7B61FF), Color(0xFFB29DFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(.1),
                  blurRadius: 8,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 50),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_hospital, color: Colors.white, size: 28),
                    SizedBox(width: 8),
                    Text(
                      "Babyama Admin",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: ListView.builder(
                    itemCount: navItems.length,
                    itemBuilder: (context, index) {
                      final item = navItems[index];
                      final isActive = _selectedIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive
                              ? Colors.white.withOpacity(.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Icon(item.icon,
                              color: Colors.white, size: 22),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                          ),
                          onTap: () => _onNavTap(index, context),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(color: Colors.white38, height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white),
                  title: const Text('Logout',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    context.go('/login');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          /// 🩵 MAIN CONTENT AREA
          Expanded(
            child: Column(
              children: [
                /// 🌈 TOPBAR
                Container(
                  height: 70,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.grey[850]
                        : Colors.white.withOpacity(.9),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12.withOpacity(.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Expanded(child: GlobalSearchBar()),
                      IconButton(
                        tooltip: "Toggle Theme",
                        icon: Icon(
                          isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          color: primary,
                        ),
                        onPressed: () {
                          themeNotifier.toggleTheme();
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: "Notifications",
                        icon: const Icon(Icons.notifications_none_outlined),
                        onPressed: () => context.go('/notifications'),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => context.go('/profile'),
                        child: CircleAvatar(
                          backgroundColor: primary.withOpacity(.2),
                          child: Icon(Icons.person, color: primary),
                        ),
                      ),
                    ],
                  ),
                ),

                /// 🧩 PAGE BODY
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String title;
  final IconData icon;
  final String route;
  _NavItem(this.title, this.icon, this.route);
}
