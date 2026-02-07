import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/order.dart';
import '../models/result.dart';

class OrderService {
  final _supabase = SupabaseService().client;

  Future<List<Order>> getOrdersByPatient(String patientId) async {
    final response = await _supabase
        .from('orders')
        .select()
        .eq('patient_id', patientId)
        .order('ordered_at', ascending: false);

    return (response as List).map((json) => Order.fromJson(json)).toList();
  }

  Future<void> addOrder(Order order) async {
    await _supabase
        .from('orders')
        .insert(order.toJson());
  }

  Future<void> updateOrderStatus(String id, String status) async {
    final updates = {'status': status};
    if (status == 'completed') {
      updates['completed_at'] = DateTime.now().toIso8601String();
    }

    await _supabase
        .from('orders')
        .update(updates)
        .eq('id', id);
  }

  // Results
  Future<Result?> getResultByOrder(String orderId) async {
    final response = await _supabase
        .from('results')
        .select()
        .eq('order_id', orderId)
        .single();

    return response != null ? Result.fromJson(response) : null;
  }

  Future<void> addResult(Result result) async {
    await _supabase
        .from('results')
        .insert(result.toJson());
  }

  Future<void> updateResult(String id, Map<String, dynamic> updates) async {
    await _supabase
        .from('results')
        .update(updates)
        .eq('id', id);
  }

  Future<void> deleteOrder(String id) async {
    await _supabase
        .from('orders')
        .delete()
        .eq('id', id);
  }
}