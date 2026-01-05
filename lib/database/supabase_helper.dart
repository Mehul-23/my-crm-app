import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer.dart';
import '../models/vehicle.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  SupabaseClient get client => Supabase.instance.client;

  // Customer operations
  Future<void> insertCustomer(Customer customer) async {
    await client.from('customers').insert(customer.toJson());
  }

  Future<List<Customer>> getAllCustomers() async {
    try {
      final response = await client
          .from('customers')
          .select()
          .order('created_at', ascending: false);
      return (response as List).map((json) => Customer.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching customers: $e');
      rethrow;
    }
  }

  Future<Customer?> getCustomer(String id) async {
    final response = await client
        .from('customers')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (response != null) {
      return Customer.fromJson(response);
    }
    return null;
  }

  Future<void> updateCustomer(Customer customer) async {
    await client
        .from('customers')
        .update(customer.toJson())
        .eq('id', customer.id);
  }

  Future<void> deleteCustomer(String id) async {
    await client.from('customers').delete().eq('id', id);
    // Vehicles will be automatically deleted by CASCADE in Supabase
  }

  // Vehicle operations
  Future<void> insertVehicle(Vehicle vehicle) async {
    await client.from('vehicles').insert(vehicle.toJson());
  }

  Future<List<Vehicle>> getAllVehicles() async {
    try {
      final response = await client
          .from('vehicles')
          .select()
          .order('created_at', ascending: false);
      return (response as List).map((json) => Vehicle.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching vehicles: $e');
      rethrow;
    }
  }

  Future<Vehicle?> getVehicle(String id) async {
    final response = await client
        .from('vehicles')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (response != null) {
      return Vehicle.fromJson(response);
    }
    return null;
  }

  Future<List<Vehicle>> getVehiclesByCustomer(String customerId) async {
    final response = await client
        .from('vehicles')
        .select()
        .eq('customerId', customerId)
        .order('createdAt', ascending: false);
    return (response as List).map((json) => Vehicle.fromJson(json)).toList();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await client.from('vehicles').update(vehicle.toJson()).eq('id', vehicle.id);
  }

  Future<void> deleteVehicle(String id) async {
    await client.from('vehicles').delete().eq('id', id);
  }
}
