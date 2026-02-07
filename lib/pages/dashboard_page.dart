import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user.dart';
import './patients/patients_list_page.dart';
import './appointments/appointments_page.dart';
import './audit/audit_logs_page.dart';
import './users/users_management_page.dart';
import 'ai_chat.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _authService = AuthService();
  final _userService = UserService();
  AppUser? _currentUser;
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    setState(() => _isLoading = true);
    try {
      _currentUser = await _userService.getCurrentUser();
    } catch (e) {
      print('Error loading user: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Widget> get _pages {
    final pages = [
      const PatientsListPage(),
      const AppointmentsPage(),
      const MedicalChatPage(),
    ];

    if (_currentUser!.isAdmin) {
      pages.add(const AuditLogsPage());
      pages.add(const UsersManagementPage());
    }

    return pages;
  }

  List<NavigationRailDestination> get _railItems {
    final items = [
      const NavigationRailDestination(
        icon: Icon(Icons.people_outline),
        selectedIcon: Icon(Icons.people),
        label: Text('Patients'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.calendar_today_outlined),
        selectedIcon: Icon(Icons.calendar_today),
        label: Text('Appointments'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.chat_outlined),
        selectedIcon: Icon(Icons.chat),
        label: Text('AI Agent'),
      ),
    ];

    if (_currentUser?.isAdmin ?? false) {
      items.addAll([
        const NavigationRailDestination(
          icon: Icon(Icons.assessment_outlined),
          selectedIcon: Icon(Icons.assessment),
          label: Text('Audit'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.supervised_user_circle_outlined),
          selectedIcon: Icon(Icons.supervised_user_circle),
          label: Text('Users'),
        ),
      ]);
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading Dashboard...', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.medical_services, color: Colors.white),
            const SizedBox(width: 8),
            Text('Welcome '),
            Text('${_currentUser?.fullName}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(onPressed: (){_authService.signOut();}, child: Text("Logout",style: TextStyle(color: Colors.red),))
        ],
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Row(
        children: [
          // LEFT NAVIGATION RAIL
          NavigationRail(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            labelType: NavigationRailLabelType.all,
            backgroundColor: Colors.blue.shade700,
            destinations: _railItems,
            indicatorColor: Colors.white,
            selectedLabelTextStyle: TextStyle(color: Colors.white),
            unselectedLabelTextStyle: TextStyle(color: Colors.white),
            selectedIconTheme: IconThemeData(color: Colors.blue),
            unselectedIconTheme: IconThemeData(color: Colors.white),
          ),

          // MAIN CONTENT
          Expanded(
            child: Center(
              child: Container(
                width: 1000,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFf8f9fa),
                      const Color(0xFFe9ecef),
                    ],
                  ),
                ),
                child: IndexedStack(
                  index: _currentIndex,
                  children: _pages,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.blue),
            SizedBox(width: 8),
            Text('Confirm Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _authService.signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
