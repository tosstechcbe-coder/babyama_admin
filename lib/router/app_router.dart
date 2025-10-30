import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// 🔹 Dashboard & Screens
import '../ui/screens/dashboard_admin.dart';
import '../ui/screens/dashboard_doctor.dart';
import '../ui/screens/dashboard_pharmacy.dart';
import '../ui/screens/dashboard_reception.dart';

// 🔹 Core Sections
import '../ui/screens/appointments_page.dart';
import '../ui/screens/users_page.dart';
import '../ui/screens/doctors_page.dart';
import '../ui/screens/inventory_page.dart';
import '../ui/screens/billing_page.dart';
import '../ui/screens/settings_page.dart';

// 🔹 Insights & Tools
import '../ui/screens/department_insights.dart';
import '../ui/screens/ai_insights.dart';
import '../ui/screens/notifications_center.dart';
import '../ui/screens/appointment_calendar.dart';
import '../ui/screens/bulk_import_page.dart';
import '../ui/screens/create_user_dialog.dart';


// 🔹 Theme color constant (for consistent purple tone)
const Color _primaryColor = Color(0xFF7B61FF);

/// ✅ AppRouter configuration
final GoRouter appRouter = GoRouter(
  routes: [
    // 🏠 Dashboard - Admin
    GoRoute(
      path: '/dashboard',
      name: 'dashboard_admin',
      builder: (context, state) => const DashboardAdmin(),
    ),

    // 🩺 Doctor Dashboard
    GoRoute(
      path: '/dashboard-doctor',
      name: 'dashboard_doctor',
      builder: (context, state) => const DashboardDoctor(),
    ),

    // 💊 Pharmacy Dashboard
    GoRoute(
      path: '/dashboard-pharmacy',
      name: 'dashboard_pharmacy',
      builder: (context, state) => const DashboardPharmacy(),
    ),

    // 🧾 Reception Dashboard
    GoRoute(
      path: '/dashboard-reception',
      name: 'dashboard_reception',
      builder: (context, state) => const DashboardReception(),
    ),

    // 📅 Appointments
    GoRoute(
      path: '/appointments',
      name: 'appointments',
      builder: (context, state) => const AppointmentsPage(),
    ),

    // 👥 Users Management
    GoRoute(
      path: '/users',
      name: 'users',
      builder: (context, state) => const UsersPage(),
    ),

    // 🧑‍⚕️ Doctors
    GoRoute(
      path: '/doctors',
      name: 'doctors',
      builder: (context, state) => const DoctorsPage(),
    ),

    // 📦 Inventory
    GoRoute(
      path: '/inventory',
      name: 'inventory',
      builder: (context, state) => const InventoryPage(),
    ),

    // 💰 Billing / Invoices
    GoRoute(
      path: '/billing',
      name: 'billing',
      builder: (context, state) => const BillingPage(),
    ),

    // ⚙️ Settings
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),

    // 🔔 Notifications Center
    GoRoute(
      path: '/notifications',
      name: 'notifications_center',
      builder: (context, state) => const NotificationsCenter(),
    ),

    // 🤖 AI Insights Page
    GoRoute(
      path: '/ai-insights',
      name: 'ai_insights',
      builder: (context, state) =>
          const AiInsights(primary: _primaryColor),
    ),

    // 🧩 Department-wise Insights
    GoRoute(
      path: '/department-insights',
      name: 'department_insights',
      builder: (context, state) =>
          const DepartmentInsights(primary: _primaryColor),
    ),

    // 📆 Appointment Calendar
    GoRoute(
      path: '/calendar',
      name: 'appointment_calendar',
      builder: (context, state) => const AppointmentCalendar(),
    ),

    // 📂 Bulk Import
    GoRoute(
      path: '/bulk-import',
      name: 'bulk_import',
      builder: (context, state) => const BulkImportPage(),
    ),

    // 👤 Create User Modal Page (standalone route variant)
    GoRoute(
      path: '/create-user',
      name: 'create_user',
      builder: (context, state) => const CreateUserDialog(),
    ),
  ],
);
