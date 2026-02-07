import 'package:flutter/material.dart';
import '../../services/order_service.dart';
import '../../models/order.dart';
import '../../services/supabase_service.dart';

class AddEditOrderPage extends StatefulWidget {
  final String patientId;
  final Order? order;

  const AddEditOrderPage({super.key, required this.patientId, this.order});

  @override
  State<AddEditOrderPage> createState() => _AddEditOrderPageState();
}

class _AddEditOrderPageState extends State<AddEditOrderPage> {
  final _formKey = GlobalKey<FormState>();
  final _orderService = OrderService();

  final _testNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedType = 'lab';
  String _selectedPriority = 'routine';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.order != null) {
      _testNameController.text = widget.order!.testName;
      _descriptionController.text = widget.order!.description ?? '';
      _selectedType = widget.order!.orderType;
      _selectedPriority = widget.order!.priority;
    }
  }

  @override
  void dispose() {
    _testNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final order = Order(
        id: widget.order?.id ?? '',
        patientId: widget.patientId,
        orderType: _selectedType,
        testName: _testNameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        status: 'ordered',
        orderedBy: SupabaseService().client.auth.currentUser!.id,
        orderedAt: DateTime.now(),
        priority: _selectedPriority,
      );

      if (widget.order == null) {
        await _orderService.addOrder(order);
      } else {
        // For update, we might want to create a different method
        // Currently using addOrder for both for simplicity
        await _orderService.addOrder(order);
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving order: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  IconData _getOrderTypeIcon(String type) {
    switch (type) {
      case 'lab':
        return Icons.science;
      case 'radiology':
        return Icons.scanner;
      case 'procedure':
        return Icons.medical_services;
      default:
        return Icons.list_alt;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.order == null ? 'New Order' : 'Edit Order',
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
                          'Order Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 20),

                        // Order Type
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          decoration: InputDecoration(
                            labelText: 'Order Type',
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
                            prefixIcon: Icon(Icons.category, color: Colors.blue.shade700),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'lab',
                              child: Row(
                                children: [
                                  Icon(Icons.science, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Laboratory Test'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'radiology',
                              child: Row(
                                children: [
                                  Icon(Icons.scanner, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Radiology'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'procedure',
                              child: Row(
                                children: [
                                  Icon(Icons.medical_services, color: Colors.blue.shade700, size: 20),
                                  const SizedBox(width: 12),
                                  const Text('Procedure'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(() => _selectedType = value!),
                        ),
                        const SizedBox(height: 16),

                        // Test/Procedure Name
                        TextFormField(
                          controller: _testNameController,
                          decoration: InputDecoration(
                            labelText: _selectedType == 'lab'
                                ? 'Test Name'
                                : _selectedType == 'radiology'
                                ? 'Imaging Study'
                                : 'Procedure Name',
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
                            prefixIcon: Icon(_getOrderTypeIcon(_selectedType), color: Colors.blue.shade700),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Priority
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
                                  const Text('Routine'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'urgent',
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.orange, size: 16),
                                  const SizedBox(width: 8),
                                  const Text('Urgent'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'stat',
                              child: Row(
                                children: [
                                  Icon(Icons.circle, color: Colors.red, size: 16),
                                  const SizedBox(width: 8),
                                  const Text('Stat (Immediate)'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(() => _selectedPriority = value!),
                        ),
                        const SizedBox(height: 16),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          decoration: InputDecoration(
                            labelText: 'Description / Instructions',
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
                            prefixIcon: Icon(Icons.description, color: Colors.blue.shade700),
                          ),
                          maxLines: 4,
                        ),
                        const SizedBox(height: 32),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveOrder,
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
                                  widget.order == null ? Icons.add : Icons.save,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.order == null ? 'Create Order' : 'Update Order',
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