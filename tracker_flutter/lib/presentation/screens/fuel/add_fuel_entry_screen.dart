import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/fuel_entry_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/fuel_entry_provider.dart';
import '../../../providers/vehicle_provider.dart';

class AddFuelEntryScreen extends ConsumerStatefulWidget {
  const AddFuelEntryScreen({super.key});

  @override
  ConsumerState<AddFuelEntryScreen> createState() => _AddFuelEntryScreenState();
}

class _AddFuelEntryScreenState extends ConsumerState<AddFuelEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _litersCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();
  bool _isLoading = false;
  String? _selectedVehicleId;
  String? _selectedVehicleName;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _litersCtrl.dispose();
    _amountCtrl.dispose();
    _mileageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un véhicule.')),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final user = ref.read(userProvider);
      if (user == null) return;

      final entry = FuelEntryModel(
        id: '',
        vehicleId: _selectedVehicleId!,
        vehicleName: _selectedVehicleName!,
        liters: double.parse(_litersCtrl.text.trim().replaceAll(',', '.')),
        amount: double.parse(_amountCtrl.text.trim().replaceAll(',', '.')),
        date: _selectedDate,
        mileage: double.parse(_mileageCtrl.text.trim().replaceAll(',', '.')),
        userId: user.uid,
      );

      await ref.read(fuelEntryRepositoryProvider).addFuelEntry(entry);

      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final dateFmt = DateFormat(AppConstants.displayDateFormat);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un plein'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.fuelEntries);
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              vehiclesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Erreur véhicules: $e'),
                data: (vehicles) => DropdownButtonFormField<String>(
                  initialValue: _selectedVehicleId,
                  decoration: const InputDecoration(
                    labelText: 'Véhicule',
                    prefixIcon: Icon(Icons.directions_car_outlined),
                  ),
                  items: vehicles
                      .map((v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(v.displayName),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    final v = vehicles.firstWhere((x) => x.id == val);
                    setState(() {
                      _selectedVehicleId = val;
                      _selectedVehicleName = v.displayName;
                    });
                  },
                  validator: (v) =>
                      v == null ? 'Sélectionnez un véhicule' : null,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(dateFmt.format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _litersCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Litres',
                  prefixIcon: Icon(Icons.water_drop_outlined),
                  suffixText: 'L',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Champ requis';
                  if (double.tryParse(v.trim().replaceAll(',', '.')) == null) {
                    return 'Nombre invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Montant',
                  prefixIcon: Icon(Icons.payments_outlined),
                  suffixText: 'DH',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Champ requis';
                  if (double.tryParse(v.trim().replaceAll(',', '.')) == null) {
                    return 'Nombre invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mileageCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Kilométrage',
                  prefixIcon: Icon(Icons.speed_outlined),
                  suffixText: 'km',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Champ requis';
                  if (double.tryParse(v.trim().replaceAll(',', '.')) == null) {
                    return 'Nombre invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
