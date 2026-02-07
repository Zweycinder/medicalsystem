import 'package:flutter/material.dart';
import '../../services/encounter_service.dart';
import '../../models/vital.dart';
import '../../services/supabase_service.dart';

class VitalsPage extends StatefulWidget {
  final String encounterId;

  const VitalsPage({super.key, required this.encounterId});

  @override
  State<VitalsPage> createState() => _VitalsPageState();
}

class _VitalsPageState extends State<VitalsPage> {
  final EncounterService _encounterService = EncounterService();
  final List<TextEditingController> _controllers = List.generate(10, (index) => TextEditingController());
  bool _isLoading = false;
  bool _hasExistingData = false;
  List<Vital> _existingVitals = [];

  @override
  void initState() {
    super.initState();
    _loadExistingVitals();
  }

  Future<void> _loadExistingVitals() async {
    try {
      _existingVitals = await _encounterService.getVitalsByEncounter(widget.encounterId);
      if (_existingVitals.isNotEmpty) {
        final vital = _existingVitals.first;
        _controllers[0].text = vital.bloodPressureSystolic?.toString() ?? '';
        _controllers[1].text = vital.bloodPressureDiastolic?.toString() ?? '';
        _controllers[2].text = vital.heartRate?.toString() ?? '';
        _controllers[3].text = vital.respiratoryRate?.toString() ?? '';
        _controllers[4].text = vital.temperature?.toString() ?? '';
        _controllers[5].text = vital.oxygenSaturation?.toString() ?? '';
        _controllers[6].text = vital.height?.toString() ?? '';
        _controllers[7].text = vital.weight?.toString() ?? '';
        _controllers[8].text = vital.bmi?.toString() ?? '';
        _controllers[9].text = vital.notes ?? '';
        setState(() => _hasExistingData = true);
      }
    } catch (e) {
      print('Error loading vitals: $e');
    }
  }

  Future<void> _saveVitals() async {
    setState(() => _isLoading = true);

    try {
      // Calculate BMI if height and weight are provided
      double? bmi;
      final height = _controllers[6].text.isEmpty ? null : double.tryParse(_controllers[6].text);
      final weight = _controllers[7].text.isEmpty ? null : double.tryParse(_controllers[7].text);

      if (height != null && weight != null && height > 0) {
        final heightInMeters = height / 100; // convert cm to meters
        bmi = weight / (heightInMeters * heightInMeters);
        _controllers[8].text = bmi.toStringAsFixed(1);
      }

      final vital = Vital(
        id: _hasExistingData ? _existingVitals.first.id : '',
        encounterId: widget.encounterId,
        takenBy: SupabaseService().client.auth.currentUser!.id,
        bloodPressureSystolic: _controllers[0].text.isEmpty ? null : int.tryParse(_controllers[0].text),
        bloodPressureDiastolic: _controllers[1].text.isEmpty ? null : int.tryParse(_controllers[1].text),
        heartRate: _controllers[2].text.isEmpty ? null : int.tryParse(_controllers[2].text),
        respiratoryRate: _controllers[3].text.isEmpty ? null : int.tryParse(_controllers[3].text),
        temperature: _controllers[4].text.isEmpty ? null : double.tryParse(_controllers[4].text),
        oxygenSaturation: _controllers[5].text.isEmpty ? null : double.tryParse(_controllers[5].text),
        height: height,
        weight: weight,
        bmi: bmi,
        notes: _controllers[9].text.isEmpty ? null : _controllers[9].text,
        takenAt: DateTime.now(),
      );

      await _encounterService.addVital(vital);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vitals ${_hasExistingData ? 'updated' : 'saved'} successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving vitals: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    for (final controller in _controllers) {
      controller.clear();
    }
    setState(() => _hasExistingData = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Vitals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearForm,
            tooltip: 'Clear Form',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'Vital Signs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Blood Pressure
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[0],
                    decoration: const InputDecoration(
                      labelText: 'BP Systolic',
                      border: OutlineInputBorder(),
                      suffixText: 'mmHg',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _controllers[1],
                    decoration: const InputDecoration(
                      labelText: 'BP Diastolic',
                      border: OutlineInputBorder(),
                      suffixText: 'mmHg',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Heart Rate and Respiratory Rate
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[2],
                    decoration: const InputDecoration(
                      labelText: 'Heart Rate',
                      border: OutlineInputBorder(),
                      suffixText: 'bpm',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _controllers[3],
                    decoration: const InputDecoration(
                      labelText: 'Respiratory Rate',
                      border: OutlineInputBorder(),
                      suffixText: '/min',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Temperature and Oxygen
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[4],
                    decoration: const InputDecoration(
                      labelText: 'Temperature',
                      border: OutlineInputBorder(),
                      suffixText: '°C',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _controllers[5],
                    decoration: const InputDecoration(
                      labelText: 'O₂ Saturation',
                      border: OutlineInputBorder(),
                      suffixText: '%',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Height and Weight
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[6],
                    decoration: const InputDecoration(
                      labelText: 'Height',
                      border: OutlineInputBorder(),
                      suffixText: 'cm',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _calculateBMI(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _controllers[7],
                    decoration: const InputDecoration(
                      labelText: 'Weight',
                      border: OutlineInputBorder(),
                      suffixText: 'kg',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _calculateBMI(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // BMI (auto-calculated)
            TextField(
              controller: _controllers[8],
              decoration: InputDecoration(
                labelText: 'BMI',
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey,
              ),
              readOnly: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Notes
            TextField(
              controller: _controllers[9],
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveVitals,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(_hasExistingData ? 'Update Vitals' : 'Save Vitals'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateBMI() {
    final heightText = _controllers[6].text;
    final weightText = _controllers[7].text;

    if (heightText.isNotEmpty && weightText.isNotEmpty) {
      final height = double.tryParse(heightText);
      final weight = double.tryParse(weightText);

      if (height != null && weight != null && height > 0) {
        final heightInMeters = height / 100;
        final bmi = weight / (heightInMeters * heightInMeters);
        _controllers[8].text = bmi.toStringAsFixed(1);
      }
    } else {
      _controllers[8].clear();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}