import 'package:flutter/material.dart';
import '../../services/patient_service.dart';
import '../../models/patient.dart';
import '../problems/problems_page.dart';
import 'add_edit_patient_page.dart';
import '../encounters/encounters_page.dart';
import '../medications/medications_page.dart';
import '../orders/orders_page.dart';

class PatientDetailPage extends StatefulWidget {
  final String patientId;

  const PatientDetailPage({super.key, required this.patientId});

  @override
  State<PatientDetailPage> createState() => _PatientDetailPageState();
}

class _PatientDetailPageState extends State<PatientDetailPage> {
  final PatientService _patientService = PatientService();
  Patient? _patient;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatient();
  }

  Future<void> _loadPatient() async {
    setState(() => _isLoading = true);
    try {
      _patient = await _patientService.getPatient(widget.patientId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading patient: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToSection(String section) {
    switch (section) {
      case 'encounters':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EncountersPage(patientId: widget.patientId),
          ),
        );
        break;
      case 'medications':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MedicationsPage(patientId: widget.patientId),
          ),
        );
        break;
      case 'orders':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrdersPage(patientId: widget.patientId),
          ),
        );
        break;
      case 'vitals':
        _showVitalsOptions();
        break;
      case 'problems':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProblemsPage(patientId: widget.patientId),
          ),
        );
        break;
    }
  }

  void _showVitalsOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.monitor_heart, color: Colors.red),
            SizedBox(width: 8),
            Text('Record Vitals'),
          ],
        ),
        content: const Text('Vitals are recorded for specific encounters. Please select an encounter to record vitals.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EncountersPage(patientId: widget.patientId),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Go to Encounters'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Details'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: _patient == null
                ? null
                : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditPatientPage(patient: _patient),
                ),
              ).then((_) => _loadPatient());
            },
            tooltip: 'Edit Patient',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadPatient,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _patient == null
          ? const Center(child: Text('Patient not found'))
          : Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFf8f9fa),
              Color(0xFFe9ecef),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Patient Header Card
                _buildPatientHeaderCard(),
                const SizedBox(height: 32),

                // Quick Actions Section
                _buildQuickActionsSection(),
                const SizedBox(height: 32),

                // Patient Details Section
                _buildPatientDetailsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientHeaderCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.blue.shade100,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Patient Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 24),

            // Patient Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _patient!.fullName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildInfoChip('${_patient!.age} years', Icons.cake),
                      const SizedBox(width: 12),
                      _buildInfoChip(_patient!.gender, Icons.people),
                      if (_patient!.nationalId.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        _buildInfoChip('ID: ${_patient!.nationalId}', Icons.badge),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Chip(
      backgroundColor: Colors.white.withOpacity(0.8),
      side: BorderSide.none,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.blue.shade700),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.blue.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.start,
            children: [
              _buildActionCard(
                'Encounters',
                Icons.medical_services,
                Colors.blue.shade700,
                'View and manage patient encounters',
                'encounters',
              ),
              _buildActionCard(
                'Medications',
                Icons.medication,
                Colors.green.shade700,
                'Manage prescriptions and medications',
                'medications',
              ),
              _buildActionCard(
                'Lab Orders',
                Icons.science,
                Colors.orange.shade700,
                'Order and view lab tests',
                'orders',
              ),
              _buildActionCard(
                'Vitals',
                Icons.monitor_heart,
                Colors.red.shade700,
                'Record and view vital signs',
                'vitals',
              ),
              _buildActionCard(
                'Problems',
                Icons.medical_information,
                Colors.purple.shade700,
                'Manage problem list and diagnoses',
                'problems',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, String description, String section) {
    return SizedBox(
      width: 280,
      child: Card(
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () => _navigateToSection(section),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: color, width: 4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 24, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View →',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientDetailsSection() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Patient Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 40,
              runSpacing: 20,
              children: [
                if (_patient!.phone != null) _buildDetailItem('Phone', Icons.phone, _patient!.phone!),
                if (_patient!.email != null) _buildDetailItem('Email', Icons.email, _patient!.email!),
                if (_patient!.address != null) _buildDetailItem('Address', Icons.location_on, _patient!.address!),
                _buildDetailItem('Date of Birth', Icons.cake, _patient!.dateOfBirth.toString().substring(0, 10)),
                _buildDetailItem('Patient ID', Icons.badge, _patient!.nationalId.isEmpty ? 'Not provided' : _patient!.nationalId),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, IconData icon, String value) {
    return SizedBox(
      width: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}