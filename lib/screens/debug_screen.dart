import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  String _status = 'Testing connection...';
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _vehicles = [];

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  Future<void> _testConnection() async {
    try {
      final client = Supabase.instance.client;
      
      setState(() {
        _status = 'Connected to Supabase!\n\nFetching customers...';
      });

      // Test customers table
      final customersResponse = await client.from('customers').select();
      _customers = List<Map<String, dynamic>>.from(customersResponse);

      setState(() {
        _status = 'Found ${_customers.length} customers\n\nFetching vehicles...';
      });

      // Test vehicles table
      final vehiclesResponse = await client.from('vehicles').select();
      _vehicles = List<Map<String, dynamic>>.from(vehiclesResponse);

      setState(() {
        _status =
            '✅ Success!\n\nCustomers: ${_customers.length}\nVehicles: ${_vehicles.length}';
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error:\n\n$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Connection Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _status = 'Testing connection...';
                _customers = [];
                _vehicles = [];
              });
              _testConnection();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Connection Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(_status, style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            if (_customers.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Customers in Database',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._customers.map((customer) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              '• ${customer['name']} - ${customer['contact_number']}',
                              style: const TextStyle(fontSize: 14),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ],
            if (_vehicles.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Vehicles in Database',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._vehicles.map((vehicle) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              '• ${vehicle['car_model']} - ${vehicle['register_number']}',
                              style: const TextStyle(fontSize: 14),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
