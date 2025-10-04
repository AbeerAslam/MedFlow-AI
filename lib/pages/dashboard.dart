import 'package:flutter/material.dart';
import 'package:medflow_ai/pages/admin/availability_page.dart';
import 'package:medflow_ai/pages/admin/home_page.dart';
import 'package:medflow_ai/pages/login_page.dart';
import 'package:medflow_ai/pages/patient/appointment_chatbot_interface.dart';
import 'package:medflow_ai/pages/patient/appointment_page.dart';
import 'package:medflow_ai/pages/patient/home_page.dart';
import '../../pages/admin/doctor_page.dart';
import 'admin/patient_page.dart';
import '../models/side_nav_item.dart';
import '../services/patient_service.dart';
import '../widgets/app_scaffold.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  final String contact;
  final PatientService patientService;

  const DashboardScreen({
    super.key,
    required this.role,
    required this.contact,
    required this.patientService,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _activeRoute = '/home';

  List<SideNavItem> _buildNavItems(String role) {
    switch (role) {
      case 'patient':
        return const [
          SideNavItem(label: 'Home', icon: Icons.home, route: '/home'),
          SideNavItem(label: 'My Appointments', icon: Icons.calendar_today, route: '/appointments'),
          SideNavItem(label: 'AI Chat', icon: Icons.chat, route: '/chat'),
          SideNavItem(label: 'Voice Notes', icon: Icons.mic, route: '/voice'),
        ];
      case 'admin':
        return const [
          SideNavItem(label: 'Home', icon: Icons.home, route: '/home'),
          SideNavItem(label: 'Patients', icon: Icons.personal_injury_outlined, route: '/patients'),
          SideNavItem(label: 'Doctors', icon: Icons.person_pin_outlined, route: '/doctor'),
          SideNavItem(label: 'Availability', icon: Icons.schedule, route: '/availability'),
        ];
      default:
        return [];
    }
  }

  void _onNavItemSelected(String route) {
    setState(() => _activeRoute = route);
  }

  void _logout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.role == 'admin'
        ? {
      '/home': const AdminDashboard(),
      '/patients': PatientsPage(service: widget.patientService),
      '/doctor':  DoctorsPage(),
      '/availability':  AvailabilityPage(),
    }
        : {
      '/home': const PatientDashboard(),
      '/appointments':  AppointmentPage(),
      '/chat': const AppointmentChatbotInterface(),
      //'/voice': const Placeholder(),
    };

    return SafeArea(
      child: AppScaffold(
        role: widget.role,
        contact: widget.contact,
        navItems: _buildNavItems(widget.role),
        selectedRoute: _activeRoute,
        onNavItemSelected: _onNavItemSelected,
        onLogout: _logout,
        // appBar: AppBar(automaticallyImplyLeading: false,
        //   title: const Center(child: Text('Medical Flow Dashboard')),
        //   backgroundColor: const Color(0xFF1B263B),
        // ),
        body: pages[_activeRoute] ?? const Center(child: Text('Page not found')),
      ),
    );
  }
}
