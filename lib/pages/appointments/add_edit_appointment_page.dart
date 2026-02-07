import 'package:flutter/material.dart';
import '../../services/appointment_service.dart';
import '../../services/patient_service.dart';
import '../../services/user_service.dart';
import '../../models/appointment.dart';
import '../../models/patient.dart';
import '../../models/user.dart';

class AddEditAppointmentPage extends StatefulWidget {
  final Appointment? appointment;

  const AddEditAppointmentPage({super.key, this.appointment});

  @override
  State<AddEditAppointmentPage> createState() => _AddEditAppointmentPageState();
}

class _AddEditAppointmentPageState extends State<AddEditAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  final _appointmentService = AppointmentService();
  final _patientService = PatientService();
  final _userService = UserService();

  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();

  List<Patient> _patients = [];
  List<AppUser> _doctors = [];
  Patient? _selectedPatient;
  AppUser? _selectedDoctor;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedType = 'consultation';
  String _selectedStatus = 'scheduled';
  String _selectedPriority = 'routine';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      // Load patients and doctors in parallel
      final patientsFuture = _patientService.getPatients();
      final doctorsFuture = _userService.getUsersByRole('doctor');

      final results = await Future.wait([patientsFuture, doctorsFuture]);

      _patients = results[0] as List<Patient>;
      _doctors = results[1] as List<AppUser>;

      // If editing existing appointment, pre-fill data
      if (widget.appointment != null) {
        _reasonController.text = widget.appointment!.reason ?? '';
        _selectedType = widget.appointment!.type;
        _selectedStatus = widget.appointment!.status;
        _selectedDate = widget.appointment!.scheduledDate;
        _selectedTime = TimeOfDay.fromDateTime(widget.appointment!.scheduledDate);
        _selectedPriority = widget.appointment!.priority ?? 'routine';

        // Find and set selected patient
        final patient = _patients.firstWhere(
              (p) => p.id == widget.appointment!.patientId,
          orElse: () => _patients.first,
        );
        _selectedPatient = patient;

        // Find and set selected doctor
        final doctor = _doctors.firstWhere(
              (d) => d.id == widget.appointment!.doctorId,
          orElse: () => _doctors.first,
        );
        _selectedDoctor = doctor;
      } else {
        // Default to first patient and doctor if available
        if (_patients.isNotEmpty) _selectedPatient = _patients.first;
        if (_doctors.isNotEmpty) _selectedDoctor = _doctors.first;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading data: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade700,
              onPrimary: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade700,
              onPrimary: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPatient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a patient'),
          backgroundColor: Colors.blue.shade700,
        ),
      );
      return;
    }

    if (_selectedDoctor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a doctor'),
          backgroundColor: Colors.blue.shade700,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Combine date and time
      final scheduledDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final appointment = Appointment(
        id: widget.appointment?.id ?? '',
        patientId: _selectedPatient!.id,
        doctorId: _selectedDoctor!.id,
        scheduledDate: scheduledDate,
        status: _selectedStatus,
        type: _selectedType,
        reason: _reasonController.text.isEmpty ? null : _reasonController.text,
        priority: _selectedPriority,
        createdAt: widget.appointment?.createdAt ?? DateTime.now(),
      );

      if (widget.appointment == null) {
        await _appointmentService.addAppointment(appointment);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Appointment scheduled successfully'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      } else {
        await _appointmentService.updateAppointment(appointment.id, appointment.toJson());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Appointment updated successfully'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      String errorMessage = 'Error saving appointment: $e';

      if (e.toString().contains('row-level security') ||
          e.toString().contains('RLS') ||
          e.toString().contains('permission denied')) {
        errorMessage = 'Permission denied. Please check your user permissions.';
      } else if (e.toString().contains('priority')) {
        errorMessage = 'Database error: Priority field might be missing. Please check the appointments table has a priority column.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.appointment == null ? 'Schedule Appointment' : 'Edit Appointment',
          style: const TextStyle(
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
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      )
          : SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: 800,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Appointment Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 20),

                        // Patient Selection
                        DropdownButtonFormField<Patient>(
                          value: _selectedPatient,
                          decoration: InputDecoration(
                            labelText: 'Patient',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.person, color: Colors.blue.shade700),
                          ),
                          items: _patients.map((patient) {
                            return DropdownMenuItem(
                              value: patient,
                              child: Text(
                                '${patient.fullName} (${patient.gender}, ${patient.age} yrs)',
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (patient) => setState(() => _selectedPatient = patient),
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a patient';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Doctor Selection
                        DropdownButtonFormField<AppUser>(
                          value: _selectedDoctor,
                          decoration: InputDecoration(
                            labelText: 'Doctor',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.medical_services, color: Colors.blue.shade700),
                          ),
                          items: _doctors.map((doctor) {
                            return DropdownMenuItem(
                              value: doctor,
                              child: Text(
                                'Dr. ${doctor.fullName}${doctor.specialization != null ? ' - ${doctor.specialization}' : ''}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (doctor) => setState(() => _selectedDoctor = doctor),
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a doctor';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Date and Time Selection Row
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _selectDate(context),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'Date',
                                    labelStyle: TextStyle(color: Colors.blue.shade700),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.grey.shade400),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: Icon(Icons.calendar_today, color: Colors.blue.shade700),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      Icon(Icons.arrow_drop_down, color: Colors.blue.shade700),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: InkWell(
                                onTap: () => _selectTime(context),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'Time',
                                    labelStyle: TextStyle(color: Colors.blue.shade700),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.grey.shade400),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: Icon(Icons.access_time, color: Colors.blue.shade700),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _selectedTime.format(context),
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      Icon(Icons.arrow_drop_down, color: Colors.blue.shade700),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Appointment Type
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          decoration: InputDecoration(
                            labelText: 'Appointment Type',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.type_specimen, color: Colors.blue.shade700),
                          ),
                          items: [
                            'consultation',
                            'check-up',
                            'follow-up',
                            'emergency',
                            'surgery',
                            'therapy'
                          ].map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(
                                type.replaceAll('-', ' ').toTitleCase(),
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedType = value!),
                        ),
                        const SizedBox(height: 16),

                        // Priority Selection
                        DropdownButtonFormField<String>(
                          value: _selectedPriority,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.priority_high, color: Colors.blue.shade700),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'routine',
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.green, size: 16),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Routine',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'urgent',
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.orange, size: 16),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Urgent',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'stat',
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.red, size: 16),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Stat (Immediate)',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(() => _selectedPriority = value!),
                        ),
                        const SizedBox(height: 16),

                        // Status (only for editing)
                        if (widget.appointment != null) ...[
                          DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: InputDecoration(
                              labelText: 'Status',
                              labelStyle: TextStyle(color: Colors.blue.shade700),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: Icon(Icons.work, color: Colors.blue.shade700),
                            ),
                            items: [
                              'scheduled',
                              'completed',
                              'cancelled',
                              'no-show'
                            ].map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status.replaceAll('-', ' ').toTitleCase(),
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) => setState(() => _selectedStatus = value!),
                          ),
                          const SizedBox(height: 16),
                        ],

                        const SizedBox(height: 8),
                        const Text(
                          'Visit Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 16),

                        // Reason for Visit
                        TextFormField(
                          controller: _reasonController,
                          decoration: InputDecoration(
                            labelText: 'Reason for Visit',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.note, color: Colors.blue.shade700),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Additional Notes
                        TextFormField(
                          controller: _notesController,
                          decoration: InputDecoration(
                            labelText: 'Additional Notes (Optional)',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(Icons.notes, color: Colors.blue.shade700),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 32),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveAppointment,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  widget.appointment == null
                                      ? Icons.calendar_today
                                      : Icons.save,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.appointment == null
                                      ? 'Schedule Appointment'
                                      : 'Update Appointment',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Cancel Button
                        if (widget.appointment != null)
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton(
                              onPressed: _isSaving ? null : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: Colors.grey.shade400),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Extension to convert string to title case
extension StringCasingExtension on String {
  String toTitleCase() {
    return split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}