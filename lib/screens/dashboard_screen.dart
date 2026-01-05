import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/crm_provider.dart';
import '../utils/bill_generator.dart';
import 'customer_form_screen.dart';
import 'vehicle_form_screen.dart';
import 'debug_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'KINI AUTOMOTIVES',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              'VASAI • MUMBAI • THANE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w300,
                color: Colors.white.withOpacity(0.9),
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        toolbarHeight: 70,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DebugScreen()),
              );
            },
            tooltip: 'Debug Connection',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              try {
                await Provider.of<CrmProvider>(
                  context,
                  listen: false,
                ).loadData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data refreshed successfully'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error refreshing: $e'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
              }
            },
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: _selectedIndex == 0
                    ? 'Search customers by name, contact, email, location...'
                    : 'Search vehicles by model, register number, service...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: _selectedIndex == 0
                ? CustomersListView(searchQuery: _searchQuery)
                : VehiclesListView(searchQuery: _searchQuery),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Customers'),
          NavigationDestination(
            icon: Icon(Icons.directions_car),
            label: 'Vehicles',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_selectedIndex == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CustomerFormScreen(),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const VehicleFormScreen(),
              ),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: Text(_selectedIndex == 0 ? 'Add Customer' : 'Add Vehicle'),
      ),
    );
  }
}

class CustomersListView extends StatelessWidget {
  final String searchQuery;

  const CustomersListView({super.key, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Consumer<CrmProvider>(
      builder: (context, provider, child) {
        final filteredCustomers = provider.customers.where((customer) {
          if (searchQuery.isEmpty) return true;
          return customer.name.toLowerCase().contains(searchQuery) ||
              customer.contactNumber.toLowerCase().contains(searchQuery) ||
              customer.email.toLowerCase().contains(searchQuery) ||
              customer.address.toLowerCase().contains(searchQuery) ||
              customer.branch.toLowerCase().contains(searchQuery);
        }).toList();

        Widget content;

        if (provider.customers.isEmpty) {
          content = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 100, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No customers yet',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first customer',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        } else if (filteredCustomers.isEmpty) {
          content = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 100, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No customers found',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your search',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        } else {
          content = ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredCustomers.length,
            itemBuilder: (context, index) {
              final customer = filteredCustomers[index];
              final vehicleCount = provider
                  .getVehiclesByCustomer(customer.id)
                  .length;
              final pendingCount = provider
                  .getVehiclesByCustomer(customer.id)
                  .where((v) => v.serviceStatus > 0)
                  .length;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    child: Text(customer.name[0].toUpperCase()),
                  ),
                  title: Text(
                    customer.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(customer.contactNumber),
                      Text(
                        '$vehicleCount vehicle${vehicleCount != 1 ? 's' : ''}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CustomerFormScreen(customer: customer),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 20,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          _showDeleteDialog(
                            context,
                            'Delete Customer',
                            'Are you sure you want to delete this customer? All associated vehicles will also be deleted.',
                            () => provider.deleteCustomer(customer.id),
                          );
                        },
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(Icons.email, 'Email', customer.email),
                          _buildDetailRow(
                            Icons.location_on,
                            'Address',
                            customer.address,
                          ),
                          _buildDetailRow(
                            Icons.business,
                            'Branch',
                            customer.branch,
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Vehicles ($vehicleCount)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => VehicleFormScreen(
                                        preSelectedCustomerId: customer.id,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Vehicle'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (vehicleCount > 0)
                            ...provider.getVehiclesByCustomer(customer.id).map((
                              vehicle,
                            ) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                color: const Color(0xFF5A5A5A).withOpacity(0.1),
                                child: ExpansionTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.directions_car,
                                    size: 20,
                                  ),
                                  title: Text(
                                    vehicle.carModel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vehicle.registerNumber,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        '${vehicle.serviceSelected} • ₹${vehicle.payment.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  VehicleFormScreen(
                                                    vehicle: vehicle,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 18,
                                          color: Colors.red,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () {
                                          _showDeleteDialog(
                                            context,
                                            'Delete Vehicle',
                                            'Are you sure you want to delete this vehicle?',
                                            () => provider.deleteVehicle(
                                              vehicle.id,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildVehicleInfoRow(
                                            Icons.confirmation_number,
                                            'Register Number',
                                            vehicle.registerNumber,
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.build,
                                            'Service',
                                            vehicle.serviceSelected,
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.verified_user,
                                            'Warranty',
                                            vehicle.warranty,
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.currency_rupee,
                                            'Payment',
                                            '₹${vehicle.payment.toStringAsFixed(2)}',
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.receipt,
                                            'GST Number',
                                            vehicle.gstNumber,
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.calendar_today,
                                            'Added On',
                                            '${vehicle.createdAt.day}/${vehicle.createdAt.month}/${vehicle.createdAt.year}',
                                          ),
                                          const Divider(height: 16),
                                          _buildVehicleInfoRow(
                                            Icons.info_outline,
                                            'Service Status',
                                            '${vehicle.serviceStatus} pending',
                                          ),
                                          if (vehicle.serviceDate != null) ...[
                                            const Divider(height: 16),
                                            _buildVehicleInfoRow(
                                              Icons.event,
                                              'Service Date',
                                              '${vehicle.serviceDate!.day}/${vehicle.serviceDate!.month}/${vehicle.serviceDate!.year}',
                                            ),
                                          ],
                                          if (vehicle.billPath != null) ...[
                                            const Divider(height: 16),
                                            _buildVehicleInfoRow(
                                              Icons.description,
                                              'Bill',
                                              vehicle.billPath!
                                                  .split('/')
                                                  .last
                                                  .split('\\')
                                                  .last,
                                            ),
                                          ],
                                          const Divider(height: 16),
                                          Center(
                                            child: ElevatedButton.icon(
                                              onPressed: () async {
                                                await BillGenerator.generateBill(
                                                  customer,
                                                  vehicle,
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.picture_as_pdf,
                                              ),
                                              label: const Text(
                                                'Generate Bill',
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 24,
                                                      vertical: 12,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            })
                          else
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child: Text(
                                'No vehicles added yet',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadData(),
          child: content,
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildVehicleInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class VehiclesListView extends StatelessWidget {
  final String searchQuery;

  const VehiclesListView({super.key, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Consumer<CrmProvider>(
      builder: (context, provider, child) {
        final filteredVehicles = provider.vehicles.where((vehicle) {
          if (searchQuery.isEmpty) return true;
          final customer = provider.getCustomer(vehicle.customerId);
          return vehicle.carModel.toLowerCase().contains(searchQuery) ||
              vehicle.registerNumber.toLowerCase().contains(searchQuery) ||
              vehicle.serviceSelected.toLowerCase().contains(searchQuery) ||
              vehicle.gstNumber.toLowerCase().contains(searchQuery) ||
              (customer != null &&
                  customer.name.toLowerCase().contains(searchQuery));
        }).toList();

        Widget vehicleContent;

        if (provider.vehicles.isEmpty) {
          vehicleContent = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  size: 100,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No vehicles yet',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first vehicle',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        } else if (filteredVehicles.isEmpty) {
          vehicleContent = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 100, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No vehicles found',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your search',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        } else {
          vehicleContent = ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredVehicles.length,
            itemBuilder: (context, index) {
              final vehicle = filteredVehicles[index];
              final customer = provider.getCustomer(vehicle.customerId);

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ExpansionTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.directions_car),
                  ),
                  title: Text(
                    vehicle.carModel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vehicle.registerNumber),
                      Text(
                        '${vehicle.serviceSelected} • ₹${vehicle.payment.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      if (customer != null)
                        Text(
                          customer.name,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  VehicleFormScreen(vehicle: vehicle),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 20,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          _showDeleteDialog(
                            context,
                            'Delete Vehicle',
                            'Are you sure you want to delete this vehicle?',
                            () => provider.deleteVehicle(vehicle.id),
                          );
                        },
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(
                            Icons.build,
                            'Service',
                            vehicle.serviceSelected,
                          ),
                          _buildDetailRow(
                            Icons.verified_user,
                            'Warranty',
                            vehicle.warranty,
                          ),
                          _buildDetailRow(
                            Icons.currency_rupee,
                            'Payment',
                            '₹${vehicle.payment.toStringAsFixed(2)}',
                          ),
                          _buildDetailRow(
                            Icons.receipt,
                            'GST Number',
                            vehicle.gstNumber,
                          ),
                          if (customer != null) ...[
                            const Divider(height: 24),
                            Text(
                              'Customer Details',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildDetailRow(
                              Icons.person,
                              'Name',
                              customer.name,
                            ),
                            _buildDetailRow(
                              Icons.phone,
                              'Contact',
                              customer.contactNumber,
                            ),
                          ],
                          const Divider(height: 24),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: customer != null
                                  ? () async {
                                      await BillGenerator.generateBill(
                                        customer,
                                        vehicle,
                                      );
                                    }
                                  : null,
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('Generate Bill'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadData(),
          child: vehicleContent,
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

void _showDeleteDialog(
  BuildContext context,
  String title,
  String message,
  VoidCallback onConfirm,
) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            onConfirm();
            Navigator.pop(context);
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
