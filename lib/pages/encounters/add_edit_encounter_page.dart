import 'package:flutter/material.dart';
import '../../services/encounter_service.dart';
import '../../models/encounter.dart';
import '../../services/supabase_service.dart';

class AddEditEncounterPage extends StatefulWidget {
  final String patientId;
  final Encounter? encounter;

  const AddEditEncounterPage({super.key, required this.patientId, this.encounter});

  @override
  State<AddEditEncounterPage> createState() => _AddEditEncounterPageState();
}

class _AddEditEncounterPageState extends State<AddEditEncounterPage> {
  final _formKey = GlobalKey<FormState>();
  final _encounterService = EncounterService();

  final _chiefComplaintController = TextEditingController();
  final _subjectiveController = TextEditingController();
  final _objectiveController = TextEditingController();
  final _assessmentController = TextEditingController();
  final _planController = TextEditingController();

  String _selectedType = 'outpatient';
  String _selectedStatus = 'in-progress';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.encounter != null) {
      _chiefComplaintController.text = widget.encounter!.chiefComplaint;
      _subjectiveController.text = widget.encounter!.subjective ?? '';
      _objectiveController.text = widget.encounter!.objective ?? '';
      _assessmentController.text = widget.encounter!.assessment ?? '';
      _planController.text = widget.encounter!.plan ?? '';
      _selectedType = widget.encounter!.type;
      _selectedStatus = widget.encounter!.status;
    }
  }

  @override
  void dispose() {
    _chiefComplaintController.dispose();
    _subjectiveController.dispose();
    _objectiveController.dispose();
    _assessmentController.dispose();
    _planController.dispose();
    super.dispose();
  }

  Future<void> _saveEncounter() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final encounter = Encounter(
        id: widget.encounter?.id ?? '',
        patientId: widget.patientId,
        providerId: SupabaseService().client.auth.currentUser!.id,
        encounterDate: DateTime.now(),
        type: _selectedType,
        chiefComplaint: _chiefComplaintController.text.trim(),
        subjective: _subjectiveController.text.trim().isEmpty ? null : _subjectiveController.text.trim(),
        objective: _objectiveController.text.trim().isEmpty ? null : _objectiveController.text.trim(),
        assessment: _assessmentController.text.trim().isEmpty ? null : _assessmentController.text.trim(),
        plan: _planController.text.trim().isEmpty ? null : _planController.text.trim(),
        status: _selectedStatus,
        createdAt: widget.encounter?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.encounter == null) {
        await _encounterService.addEncounter(encounter);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Encounter created successfully'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      } else {
        await _encounterService.updateEncounter(encounter.id, encounter.toJson());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Encounter updated successfully'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving encounter: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.encounter == null ? 'New Encounter' : 'Edit Encounter',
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
      body: SingleChildScrollView(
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
                          'Encounter Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 20),

                        // Encounter Type
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          decoration: InputDecoration(
                            labelText: 'Encounter Type',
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
                            DropdownMenuItem(
                              value: 'outpatient',
                              child: Row(
                                children: [
                                  Icon(Icons.local_hospital, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Outpatient'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'inpatient',
                              child: Row(
                                children: [
                                  Icon(Icons.bed, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Inpatient'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'emergency',
                              child: Row(
                                children: [
                                  Icon(Icons.emergency, color: Colors.red, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Emergency'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'followup',
                              child: Row(
                                children: [
                                  Icon(Icons.update, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Follow-up'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(() => _selectedType = value!),
                        ),
                        const SizedBox(height: 16),

                        // Chief Complaint
                        TextFormField(
                          controller: _chiefComplaintController,
                          decoration: InputDecoration(
                            labelText: 'Chief Complaint',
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
                            prefixIcon: Icon(Icons.sick, color: Colors.blue.shade700),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter chief complaint';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Status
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
                            DropdownMenuItem(
                              value: 'in-progress',
                              child: Row(
                                children: [
                                  Icon(Icons.hourglass_bottom, color: Colors.orange, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('In Progress'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'completed',
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Completed'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'cancelled',
                              child: Row(
                                children: [
                                  Icon(Icons.cancel, color: Colors.red, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Cancelled'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(() => _selectedStatus = value!),
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'SOAP Notes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 16),

                        // Subjective
                        Text(
                          'Subjective (Patient Story)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _subjectiveController,
                          decoration: InputDecoration(
                            hintText: 'Patient\'s description of symptoms, history, concerns...',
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
                          ),
                          maxLines: 4,
                        ),
                        const SizedBox(height: 16),

                        // Objective
                        Text(
                          'Objective (Clinical Findings)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _objectiveController,
                          decoration: InputDecoration(
                            hintText: 'Vital signs, physical exam findings, test results...',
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
                          ),
                          maxLines: 4,
                        ),
                        const SizedBox(height: 16),

                        // Assessment
                        Text(
                          'Assessment (Diagnosis)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _assessmentController,
                          decoration: InputDecoration(
                            hintText: 'Diagnosis, differential diagnosis, problem list...',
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
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Plan
                        Text(
                          'Plan (Treatment)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _planController,
                          decoration: InputDecoration(
                            hintText: 'Treatment plan, medications, referrals, follow-up...',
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
                          ),
                          maxLines: 4,
                        ),
                        const SizedBox(height: 32),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveEncounter,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: _isLoading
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
                                  widget.encounter == null ? Icons.add : Icons.save,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.encounter == null ? 'Create Encounter' : 'Update Encounter',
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
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : () => Navigator.pop(context),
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