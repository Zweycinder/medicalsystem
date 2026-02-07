import 'package:flutter/material.dart';
import '../../services/encounter_service.dart';
import '../../services/patient_service.dart';
import '../../services/user_service.dart';
import '../../models/encounter.dart';
import '../../models/patient.dart';
import '../../models/user.dart';
import '../../models/vital.dart';
import '../vitals/vitals_page.dart';

class EncounterDetailPage extends StatefulWidget {
  final String encounterId;

  const EncounterDetailPage({super.key, required this.encounterId});

  @override
  State<EncounterDetailPage> createState() => _EncounterDetailPageState();
}

class _EncounterDetailPageState extends State<EncounterDetailPage> {
  final EncounterService _encounterService = EncounterService();
  final PatientService _patientService = PatientService();
  final UserService _userService = UserService();

  Encounter? _encounter;
  Patient? _patient;
  AppUser? _provider;
  List<Vital> _vitals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEncounterDetails();
  }

  Future<void> _loadEncounterDetails() async {
    setState(() => _isLoading = true);
    try {
      // Load encounter
      _encounter = await _encounterService.getEncounter(widget.encounterId);

      if (_encounter != null) {
        // Load patient
        _patient = await _patientService.getPatient(_encounter!.patientId);

        // Load provider
        _provider = await _userService.getCurrentUser();

        // Load vitals
        _vitals = await _encounterService.getVitalsByEncounter(widget.encounterId);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading encounter details: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToVitals() {
    if (_encounter != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VitalsPage(encounterId: _encounter!.id),
        ),
      ).then((_) => _loadEncounterDetails());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Encounter Details',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadEncounterDetails,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      )
          : _encounter == null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Encounter not found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: 800,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient Info Card
                  if (_patient != null)
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(
                            Icons.person,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        title: Text(
                          _patient!.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          '${_patient!.age} years • ${_patient!.gender}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Encounter Details Card
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.local_hospital,
                                color: Colors.blue.shade700,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Encounter Details',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow(
                            'Type',
                            _encounter!.type.toTitleCase(),
                            Icons.type_specimen,
                          ),
                          _buildDetailRow(
                            'Date',
                            _encounter!.encounterDate.toString().substring(0, 16),
                            Icons.calendar_today,
                          ),
                          _buildDetailRow2(
                            'Status',
                            _getStatusWidget(_encounter!.status),
                            Icons.work,
                          ),
                          _buildDetailRow(
                            'Chief Complaint',
                            _encounter!.chiefComplaint,
                            Icons.sick,
                          ),
                          if (_provider != null)
                            _buildDetailRow(
                              'Provider',
                              _provider!.fullName,
                              Icons.medical_services,
                            ),
                          _buildDetailRow(
                            'Created',
                            _encounter!.createdAt.toString().substring(0, 16),
                            Icons.access_time,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SOAP Sections
                  _buildSoapSection(
                    'Subjective',
                    _encounter!.subjective ?? 'No subjective notes recorded',
                    Icons.note_add,
                  ),
                  _buildSoapSection(
                    'Objective',
                    _encounter!.objective ?? 'No objective findings recorded',
                    Icons.search,
                  ),
                  _buildSoapSection(
                    'Assessment',
                    _encounter!.assessment ?? 'No assessment recorded',
                    Icons.assignment,
                  ),
                  _buildSoapSection(
                    'Plan',
                    _encounter!.plan ?? 'No treatment plan recorded',
                    Icons.medical_services,
                  ),

                  const SizedBox(height: 16),

                  // Vitals Section
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.monitor_heart,
                                    color: Colors.blue.shade700,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Vitals',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: _navigateToVitals,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.add, size: 20),
                                label: const Text('Record Vitals'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _vitals.isEmpty
                              ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.monitor_heart_outlined,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'No vitals recorded for this encounter',
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                              : _buildVitalsList(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow2(String label, Widget value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                value,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return _buildDetailRow2(
      label,
      Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      icon,
    );
  }

  Widget _buildSoapSection(String title, String content, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.blue.shade700),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: content.contains('No ') ? Colors.grey : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStatusWidget(String status) {
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'in-progress':
        statusColor = Colors.orange;
        statusIcon = Icons.hourglass_bottom;
        break;
      case 'completed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Row(
      children: [
        Icon(statusIcon, size: 16, color: statusColor),
        const SizedBox(width: 8),
        Text(
          status.toTitleCase(),
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildVitalsList() {
    if (_vitals.isEmpty) return Container();

    final latestVital = _vitals.first;

    return Column(
      children: [
        if (latestVital.bloodPressureSystolic != null && latestVital.bloodPressureDiastolic != null)
          _buildVitalItem(
            'Blood Pressure',
            '${latestVital.bloodPressureSystolic}/${latestVital.bloodPressureDiastolic} mmHg',
            Icons.favorite_border,
          ),
        if (latestVital.heartRate != null)
          _buildVitalItem(
            'Heart Rate',
            '${latestVital.heartRate} bpm',
            Icons.favorite,
          ),
        if (latestVital.respiratoryRate != null)
          _buildVitalItem(
            'Respiratory Rate',
            '${latestVital.respiratoryRate} breaths/min',
            Icons.air,
          ),
        if (latestVital.temperature != null)
          _buildVitalItem(
            'Temperature',
            '${latestVital.temperature}°C',
            Icons.thermostat,
          ),
        if (latestVital.oxygenSaturation != null)
          _buildVitalItem(
            'Oxygen Saturation',
            '${latestVital.oxygenSaturation}%',
            Icons.bloodtype,
          ),
        if (latestVital.height != null)
          _buildVitalItem(
            'Height',
            '${latestVital.height} cm',
            Icons.height,
          ),
        if (latestVital.weight != null)
          _buildVitalItem(
            'Weight',
            '${latestVital.weight} kg',
            Icons.monitor_weight,
          ),
        if (latestVital.bmi != null)
          _buildVitalItem(
            'BMI',
            latestVital.bmi!.toStringAsFixed(1),
            Icons.line_weight,
          ),
        if (latestVital.notes != null && latestVital.notes!.isNotEmpty)
          _buildVitalItem(
            'Notes',
            latestVital.notes!,
            Icons.notes,
          ),

        const SizedBox(height: 16),
        Divider(color: Colors.grey.shade300),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last Updated',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                latestVital.takenAt.toString().substring(0, 16),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVitalItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// Extension for title case
extension StringCasingExtension on String {
  String toTitleCase() {
    return split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}