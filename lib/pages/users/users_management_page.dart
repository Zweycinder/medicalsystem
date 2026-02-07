import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import 'add_edit_user_page.dart';

class UsersManagementPage extends StatefulWidget {
  const UsersManagementPage({super.key});

  @override
  State<UsersManagementPage> createState() => _UsersManagementPageState();
}

class _UsersManagementPageState extends State<UsersManagementPage> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  List<AppUser> _users = [];
  bool _isLoading = true;
  String _selectedRole = 'all';
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadUsers();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final currentUser = await _userService.getCurrentUser();
      setState(() {
        _currentUserId = currentUser?.id;
      });
    } catch (e) {
      print('Error loading current user: $e');
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      // Get all active users
      final doctors = await _userService.getUsersByRole('doctor');
      final nurses = await _userService.getUsersByRole('nurse');
      final admins = await _userService.getUsersByRole('admin');
      final receptionists = await _userService.getUsersByRole('receptionist');
      final labTechs = await _userService.getUsersByRole('lab_tech');

      _users = [...doctors, ...nurses, ...admins, ...receptionists, ...labTechs];
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading users: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<AppUser> get _filteredUsers {
    if (_selectedRole == 'all') return _users;
    return _users.where((user) => user.role == _selectedRole).toList();
  }

  void _showDeleteConfirmation(AppUser user) {
    final isCurrentUser = user.id == _currentUserId;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(isCurrentUser ? Icons.warning : Icons.person_remove,
                color: isCurrentUser ? Colors.orange : Colors.red),
            const SizedBox(width: 8),
            Text(isCurrentUser ? 'Cannot Delete Yourself' : 'Delete User'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCurrentUser) ...[
              const Text('You cannot delete your own account while logged in.'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Text(
                  'Please ask another administrator to manage your account.',
                  style: TextStyle(fontSize: 14, color: Colors.orange),
                ),
              ),
            ] else ...[
              Text('User: ${user.fullName}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Email: ${user.email}', style: TextStyle(color: Colors.grey.shade600)),
              Text('Role: ${user.role}', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: const Text(
                  'This will permanently delete the user from the system. This action cannot be undone.',
                  style: TextStyle(fontSize: 14, color: Colors.red),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isCurrentUser ? 'OK' : 'Cancel'),
          ),
          if (!isCurrentUser) ...[
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _deleteUser(user);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete Permanently'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _deleteUser(AppUser user) async {
    try {
      await _userService.deleteUser(user.id);
      if (mounted) {
        _loadUsers();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User "${user.fullName}" deleted successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting user: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'doctor':
        return Colors.blue;
      case 'nurse':
        return Colors.green;
      case 'lab_tech':
        return Colors.orange;
      case 'receptionist':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'doctor':
        return Icons.medical_services;
      case 'nurse':
        return Icons.medical_information;
      case 'lab_tech':
        return Icons.science;
      case 'receptionist':
        return Icons.desktop_mac;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header Section
          _buildHeaderSection(),

          // Filter Section
          _buildFilterSection(),

          // Users List
          Expanded(
            child: _buildUsersList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditUserPage()),
          ).then((_) => _loadUsers());
        },
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.person_add, size: 28),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.supervised_user_circle, color: Colors.white, size: 32),
              SizedBox(width: 12),
              Text(
                'User Management',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_users.length} user${_users.length != 1 ? 's' : ''} in system',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedRole,
            isExpanded: true,
            icon: Icon(Icons.filter_list, color: Colors.blue.shade700),
            items: [
              _buildRoleFilterItem('all', 'All Users', Icons.people),
              _buildRoleFilterItem('admin', 'Administrators', Icons.admin_panel_settings),
              _buildRoleFilterItem('doctor', 'Doctors', Icons.medical_services),
              _buildRoleFilterItem('nurse', 'Nurses', Icons.medical_information),
              _buildRoleFilterItem('lab_tech', 'Lab Technicians', Icons.science),
              _buildRoleFilterItem('receptionist', 'Receptionists', Icons.desktop_mac),
            ],
            onChanged: (value) {
              setState(() => _selectedRole = value!);
            },
          ),
        ),
      ),
    );
  }

  DropdownMenuItem<String> _buildRoleFilterItem(String value, String text, IconData icon) {
    return DropdownMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: _getRoleColor(value == 'all' ? 'admin' : value)),
          const SizedBox(width: 12),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildUsersList() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading users...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _selectedRole == 'all' ? Icons.people_outline : Icons.filter_alt_off,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              _selectedRole == 'all' ? 'No Users Found' : 'No ${_selectedRole == 'admin' ? 'Administrators' : _selectedRole + 's'}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedRole == 'all'
                  ? 'Add your first user to get started'
                  : 'No users match the current filter',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            if (_selectedRole == 'all') ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddEditUserPage()),
                  ).then((_) => _loadUsers());
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Add First User'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ListView.separated(
        itemCount: _filteredUsers.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final user = _filteredUsers[index];
          return _buildUserCard(user);
        },
      ),
    );
  }

  Widget _buildUserCard(AppUser user) {
    final isCurrentUser = user.id == _currentUserId;

    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: _getRoleColor(user.role),
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            // User Avatar with Role Icon
            Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getRoleColor(user.role).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      user.firstName[0] + user.lastName[0],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getRoleColor(user.role),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      _getRoleIcon(user.role),
                      size: 16,
                      color: _getRoleColor(user.role),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),

            // User Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (isCurrentUser)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'YOU',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildRoleChip(user.role),
                      if (user.specialization != null)
                        _buildSpecializationChip(user.specialization!),
                      if (!user.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'INACTIVE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue.shade700),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditUserPage(user: user),
                      ),
                    ).then((_) => _loadUsers());
                  },
                  tooltip: 'Edit User',
                ),
                if (!isCurrentUser) ...[
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red.shade600),
                    onPressed: () => _showDeleteConfirmation(user),
                    tooltip: 'Delete User',
                  ),
                ] else ...[
                  const SizedBox(width: 48), // Space for alignment when delete button is hidden
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChip(String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getRoleColor(role).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _getRoleColor(role).withOpacity(0.3)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: _getRoleColor(role),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSpecializationChip(String specialization) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Text(
        specialization.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.purple,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}