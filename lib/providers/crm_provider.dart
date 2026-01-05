import 'package:flutter/foundation.dart';
import '../database/supabase_helper.dart';
import '../models/customer.dart';
import '../models/vehicle.dart';

class CrmProvider extends ChangeNotifier {
  List<Customer> _customers = [];
  List<Vehicle> _vehicles = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Customer> get customers => _customers;
  List<Vehicle> get vehicles => _vehicles;

  CrmProvider() {
    loadData();
  }

  // Load data from database
  Future<void> loadData() async {
    try {
      debugPrint('Loading data from Supabase...');
      _customers = await _dbHelper.getAllCustomers();
      debugPrint('Loaded ${_customers.length} customers');
      _vehicles = await _dbHelper.getAllVehicles();
      debugPrint('Loaded ${_vehicles.length} vehicles');
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Error loading data: $e');
      debugPrint('Stack trace: $stackTrace');
      // Initialize with empty lists if loading fails
      _customers = [];
      _vehicles = [];
      notifyListeners();
      rethrow; // Re-throw to see the error in UI
    }
  }

  // Customer operations
  Future<void> addCustomer(Customer customer) async {
    await _dbHelper.insertCustomer(customer);
    _customers.add(customer);
    notifyListeners();
  }

  Future<void> updateCustomer(Customer customer) async {
    await _dbHelper.updateCustomer(customer);
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      notifyListeners();
    }
  }

  Future<void> deleteCustomer(String customerId) async {
    await _dbHelper.deleteCustomer(customerId);
    _customers.removeWhere((c) => c.id == customerId);
    _vehicles.removeWhere((v) => v.customerId == customerId);
    notifyListeners();
  }

  Customer? getCustomer(String customerId) {
    try {
      return _customers.firstWhere((c) => c.id == customerId);
    } catch (e) {
      return null;
    }
  }

  // Vehicle operations
  Future<void> addVehicle(Vehicle vehicle) async {
    await _dbHelper.insertVehicle(vehicle);
    _vehicles.add(vehicle);
    notifyListeners();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await _dbHelper.updateVehicle(vehicle);
    final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      _vehicles[index] = vehicle;
      notifyListeners();
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await _dbHelper.deleteVehicle(vehicleId);
    _vehicles.removeWhere((v) => v.id == vehicleId);
    notifyListeners();
  }

  List<Vehicle> getVehiclesByCustomer(String customerId) {
    return _vehicles.where((v) => v.customerId == customerId).toList();
  }
}
