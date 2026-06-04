import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/maintenance_category_model.dart';
import '../../../data/models/maintenance_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/maintenance_category_provider.dart';
import '../../../providers/maintenance_provider.dart';
import '../../../providers/vehicle_provider.dart';

class AddMaintenanceScreen extends ConsumerStatefulWidget {
  const AddMaintenanceScreen({super.key});

  @override
  ConsumerState<AddMaintenanceScreen> createState() =>
      _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends ConsumerState<AddMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  bool _isLoading = false;
  String? _selectedVehicleId;
  String? _selectedVehicleName;
  String? _selectedCategoryId;
  String? _selectedCategoryName;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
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

  Future<void> _addCategoryOnTheFly() async {
    final user = ref.read(userProvider);
    if (user == null) return;

    final nameCtrl = TextEditingController();
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nom de la catégorie',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => ctx.pop(nameCtrl.text.trim()),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();

    if (newName == null || newName.isEmpty) return;

    final category = MaintenanceCategoryModel(
      id: '',
      name: newName,
      userId: user.uid,
    );

    final newId = await ref
        .read(maintenanceCategoryRepositoryProvider)
        .addCategoryAndGetId(category);

    setState(() {
      _selectedCategoryId = newId;
      _selectedCategoryName = newName;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un véhicule.')),
      );
      return;
    }
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une catégorie.')),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final user = ref.read(userProvider);
      if (user == null) return;

      final maintenance = MaintenanceModel(
        id: '',
        vehicleId: _selectedVehicleId!,
        vehicleName: _selectedVehicleName!,
        categoryId: _selectedCategoryId!,
        categoryName: _selectedCategoryName!,
        description: _descCtrl.text.trim(),
        amount: double.parse(_amountCtrl.text.trim().replaceAll(',', '.')),
        date: _selectedDate,
        userId: user.uid,
      );

      await ref.read(maintenanceRepositoryProvider).addMaintenance(maintenance);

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
    final categoriesAsync = ref.watch(maintenanceCategoriesProvider);
    final dateFmt = DateFormat(AppConstants.displayDateFormat);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une maintenance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.maintenances);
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
                error: (e, _) => Text('Erreur: $e'),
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
              categoriesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Erreur: $e'),
                data: (categories) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Catégorie',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: categories
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          final c = categories.firstWhere((x) => x.id == val);
                          setState(() {
                            _selectedCategoryId = val;
                            _selectedCategoryName = c.name;
                          });
                        },
                        validator: (v) =>
                            v == null ? 'Sélectionnez une catégorie' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Nouvelle catégorie',
                      child: IconButton.filled(
                        onPressed: _addCategoryOnTheFly,
                        icon: const Icon(Icons.add),
                      ),
                    ),
                  ],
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
                controller: _descCtrl,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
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
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.maintenanceCategories),
                icon: const Icon(Icons.category_outlined),
                label: const Text('Gérer les catégories'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
