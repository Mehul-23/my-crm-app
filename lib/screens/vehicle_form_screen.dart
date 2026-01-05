import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import '../models/vehicle.dart';
import '../models/customer.dart';
import '../providers/crm_provider.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;
  final String? preSelectedCustomerId;

  const VehicleFormScreen({
    super.key,
    this.vehicle,
    this.preSelectedCustomerId,
  });

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carModelController = TextEditingController();
  final _registerNumberController = TextEditingController();
  final _warrantyController = TextEditingController();
  final _paymentController = TextEditingController();
  final _gstController = TextEditingController();

  String? _selectedCustomerId;
  String? _selectedService;
  String? _billPath;
  String? _billFileName;
  DateTime? _serviceDate;
  int _serviceStatus = 1;

  final List<String> _serviceOptions = [
    'Ceramic Coating',
    'PPF',
    'WINDOW TINTING',
    'Interior Customization',
    'Custom Wraps',
    'Painting',
    'Detailing',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.vehicle != null) {
      _selectedCustomerId = widget.vehicle!.customerId;
      _carModelController.text = widget.vehicle!.carModel;
      _registerNumberController.text = widget.vehicle!.registerNumber;
      _selectedService = widget.vehicle!.serviceSelected;
      _warrantyController.text = widget.vehicle!.warranty;
      _paymentController.text = widget.vehicle!.payment.toString();
      _gstController.text = widget.vehicle!.gstNumber;
      _billPath = widget.vehicle!.billPath;
      if (_billPath != null) {
        _billFileName = _billPath!.split('/').last.split('\\').last;
      }
      _serviceDate = widget.vehicle!.serviceDate;
      _serviceStatus = widget.vehicle!.serviceStatus;
    } else if (widget.preSelectedCustomerId != null) {
      _selectedCustomerId = widget.preSelectedCustomerId;
    }
  }

  @override
  void dispose() {
    _carModelController.dispose();
    _registerNumberController.dispose();
    _warrantyController.dispose();
    _paymentController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  Future<void> _pickBillFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null) {
        setState(() {
          _billPath = result.files.single.path;
          _billFileName = result.files.single.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking file: $e')));
      }
    }
  }

  void _saveVehicle() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCustomerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a customer')),
        );
        return;
      }

      if (_selectedService == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a service')),
        );
        return;
      }

      final provider = Provider.of<CrmProvider>(context, listen: false);

      final vehicle = Vehicle(
        id: widget.vehicle?.id ?? const Uuid().v4(),
        customerId: _selectedCustomerId!,
        carModel: _carModelController.text.trim(),
        registerNumber: _registerNumberController.text.trim().toUpperCase(),
        serviceSelected: _selectedService!,
        warranty: _warrantyController.text.trim(),
        payment: double.parse(_paymentController.text.trim()),
        gstNumber: _gstController.text.trim(),
        billPath: _billPath,
        serviceDate: _serviceDate,
        serviceStatus: _serviceStatus,
        createdAt: widget.vehicle?.createdAt ?? DateTime.now(),
      );

      if (widget.vehicle == null) {
        await provider.addVehicle(vehicle);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vehicle added successfully')),
          );
        }
      } else {
        await provider.updateVehicle(vehicle);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vehicle updated successfully')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicle Details',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      Consumer<CrmProvider>(
                        builder: (context, provider, child) {
                          if (provider.customers.isEmpty) {
                            return const Card(
                              color: Colors.orange,
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'No customers found. Please add a customer first.',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                          }

                          return DropdownButtonFormField<String>(
                            value: _selectedCustomerId,
                            decoration: const InputDecoration(
                              labelText: 'Customer *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                            items: provider.customers.map((Customer customer) {
                              return DropdownMenuItem<String>(
                                value: customer.id,
                                child: Text(
                                  '${customer.name} - ${customer.contactNumber}',
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCustomerId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a customer';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _carModelController,
                        decoration: const InputDecoration(
                          labelText: 'Car Name/Model *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter car model';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _registerNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Register Number *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.confirmation_number),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter register number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedService,
                        decoration: const InputDecoration(
                          labelText: 'Service Selected *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.build),
                        ),
                        items: _serviceOptions.map((String service) {
                          return DropdownMenuItem<String>(
                            value: service,
                            child: Text(service),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedService = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a service';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _warrantyController,
                        decoration: const InputDecoration(
                          labelText: 'Warranty *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.verified_user),
                          hintText: 'e.g., 1 Year, 6 Months',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter warranty period';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _paymentController,
                        decoration: const InputDecoration(
                          labelText: 'Payment Amount *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.currency_rupee),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter payment amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _gstController,
                        decoration: const InputDecoration(
                          labelText: 'GST Number *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.receipt),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter GST number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickBillFile,
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          _billFileName != null
                              ? 'Bill: $_billFileName'
                              : 'Upload Bill (Optional)',
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                      if (_billFileName != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Bill uploaded: $_billFileName',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 16),
                                onPressed: () {
                                  setState(() {
                                    _billPath = null;
                                    _billFileName = null;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _serviceDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2030),
                                );
                                if (date != null) {
                                  setState(() {
                                    _serviceDate = date;
                                  });
                                }
                              },
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                                _serviceDate != null
                                    ? 'Service Date: ${_serviceDate!.day}/${_serviceDate!.month}/${_serviceDate!.year}'
                                    : 'Select Service Date',
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          if (_serviceDate != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () {
                                setState(() {
                                  _serviceDate = null;
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _serviceStatus,
                        decoration: const InputDecoration(
                          labelText: 'Service Status *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.info_outline),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 0,
                            child: Text('0 pending'),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text('1 pending'),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text('2 pending'),
                          ),
                          DropdownMenuItem(
                            value: 3,
                            child: Text('3 pending'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _serviceStatus = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saveVehicle,
                icon: const Icon(Icons.save),
                label: Text(
                  widget.vehicle == null ? 'Add Vehicle' : 'Update Vehicle',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
