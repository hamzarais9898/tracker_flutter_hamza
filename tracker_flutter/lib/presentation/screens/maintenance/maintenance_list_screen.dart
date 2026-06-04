import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/maintenance_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/maintenance_provider.dart';
import '../../widgets/maintenance_tile.dart';

class MaintenanceListScreen extends ConsumerWidget {
  const MaintenanceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maintAsync = ref.watch(maintenancesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenances'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addMaintenance),
        child: const Icon(Icons.add),
      ),
      body: maintAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (maintenances) {
          if (maintenances.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.build_outlined, size: 64),
                  SizedBox(height: 16),
                  Text('Aucune maintenance enregistrée.'),
                  SizedBox(height: 8),
                  Text('Appuyez sur + pour ajouter une maintenance.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: maintenances.length,
            itemBuilder: (context, index) => MaintenanceTile(
              maintenance: maintenances[index],
              onDelete: () => _delete(ref, maintenances[index]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _delete(WidgetRef ref, MaintenanceModel m) async {
    final user = ref.read(userProvider);
    if (user == null) return;
    await ref
        .read(maintenanceRepositoryProvider)
        .deleteMaintenance(m.id, user.uid);
  }
}
