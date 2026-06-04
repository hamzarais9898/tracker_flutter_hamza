import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/vehicle_provider.dart';
import '../../widgets/expenses_pie_chart.dart';
import '../../widgets/fuel_consumption_bar_chart.dart';
import '../../widgets/maintenance_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final selectedVehicleId = ref.watch(selectedVehicleIdProvider);
    final dateRange = ref.watch(dateRangeProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: 'Filtrer par date',
            onPressed: () => _pickDateRange(context, ref, dateRange),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Déconnexion',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: vehiclesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (vehicles) => _buildBody(
          context,
          ref,
          vehicles,
          selectedVehicleId,
          dateRange,
          colorScheme,
          textTheme,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<VehicleModel> vehicles,
    String? selectedVehicleId,
    DateTimeRange? dateRange,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final user = ref.watch(userProvider);
    final userName = user?.email?.split('@').first ?? 'Utilisateur';
    final repartition = ref.watch(expensesRepartitionProvider);
    final totalFuel = repartition['gasoil'] ?? 0.0;
    final totalMaint = repartition['maintenance'] ?? 0.0;
    final totalExpenses = totalFuel + totalMaint;
    final fmt = NumberFormat('#,##0.00', 'fr_FR');

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Welcome Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, ${userName[0].toUpperCase()}${userName.substring(1)} 👋',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Voici le résumé de l\'activité de vos véhicules.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Expense Overview Card with Gradient
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colorScheme.primary, const Color(0xFF6366F1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DÉPENSES TOTALES',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white.withValues(alpha: 0.8),
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${fmt.format(totalExpenses)} DH',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 20),
              Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_gas_station_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Carburant',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              '${fmt.format(totalFuel)} DH',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.build_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Maintenance',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              '${fmt.format(totalMaint)} DH',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        _buildVehicleFilter(context, ref, vehicles, selectedVehicleId, colorScheme),
        if (dateRange != null) _buildDateRangeChip(context, ref, dateRange, colorScheme),
        _buildSectionHeader(context, 'Répartition des dépenses', textTheme),
        const SizedBox(height: 8),
        const Card(
          margin: EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: ExpensesPieChart(),
          ),
        ),
        const SizedBox(height: 8),
        _buildSectionHeader(context, 'Consommation carburant par véhicule', textTheme),
        const SizedBox(height: 8),
        const Card(
          margin: EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: FuelConsumptionBarChart(),
          ),
        ),
        const SizedBox(height: 8),
        _buildSectionHeader(context, 'Historique de maintenance', textTheme),
        _buildMaintenanceHistory(ref),
      ],
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildVehicleFilter(
    BuildContext context,
    WidgetRef ref,
    List<VehicleModel> vehicles,
    String? selectedVehicleId,
    ColorScheme colorScheme,
  ) {
    return Container(
      height: 48,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tous'),
              selected: selectedVehicleId == null,
              onSelected: (_) =>
                  ref.read(selectedVehicleIdProvider.notifier).state = null,
              backgroundColor: Colors.white,
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.primary,
              labelStyle: TextStyle(
                color: selectedVehicleId == null ? colorScheme.primary : colorScheme.onSurfaceVariant,
                fontWeight: selectedVehicleId == null ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: selectedVehicleId == null ? colorScheme.primary : colorScheme.outlineVariant,
                  width: selectedVehicleId == null ? 1.5 : 1,
                ),
              ),
            ),
          ),
          ...vehicles.map(
            (v) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(v.displayName),
                selected: selectedVehicleId == v.id,
                onSelected: (_) =>
                    ref.read(selectedVehicleIdProvider.notifier).state = v.id,
                backgroundColor: Colors.white,
                selectedColor: colorScheme.primaryContainer,
                checkmarkColor: colorScheme.primary,
                labelStyle: TextStyle(
                  color: selectedVehicleId == v.id ? colorScheme.primary : colorScheme.onSurfaceVariant,
                  fontWeight: selectedVehicleId == v.id ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: selectedVehicleId == v.id ? colorScheme.primary : colorScheme.outlineVariant,
                    width: selectedVehicleId == v.id ? 1.5 : 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeChip(
    BuildContext context,
    WidgetRef ref,
    DateTimeRange dateRange,
    ColorScheme colorScheme,
  ) {
    final fmt = DateFormat('dd/MM/yyyy');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: InputChip(
        label: Text(
          '${fmt.format(dateRange.start)} → ${fmt.format(dateRange.end)}',
        ),
        onDeleted: () =>
            ref.read(dateRangeProvider.notifier).state = null,
        avatar: const Icon(Icons.date_range_rounded, size: 18),
      ),
    );
  }

  Widget _buildMaintenanceHistory(WidgetRef ref) {
    final maintenances = ref.watch(filteredMaintenancesProvider);

    if (maintenances.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Aucune maintenance enregistrée.')),
      );
    }

    return Column(
      children: maintenances
          .take(10)
          .map((m) => MaintenanceTile(maintenance: m))
          .toList(),
    );
  }


  Future<void> _pickDateRange(
    BuildContext context,
    WidgetRef ref,
    DateTimeRange? current,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: current,
    );
    if (picked != null) {
      ref.read(dateRangeProvider.notifier).state = picked;
    }
  }
}
