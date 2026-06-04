import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/fuel_entry_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/fuel_entry_provider.dart';
import '../../widgets/fuel_entry_tile.dart';

class FuelEntryListScreen extends ConsumerWidget {
  const FuelEntryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(fuelEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pleins carburant'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addFuelEntry),
        child: const Icon(Icons.add),
      ),
      body: entriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_gas_station_outlined, size: 64),
                  SizedBox(height: 16),
                  Text('Aucun plein enregistré.'),
                  SizedBox(height: 8),
                  Text('Appuyez sur + pour ajouter un plein.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: entries.length,
            itemBuilder: (context, index) =>
                FuelEntryTile(entry: entries[index], onDelete: () => _delete(ref, entries[index])),
          );
        },
      ),
    );
  }

  Future<void> _delete(WidgetRef ref, FuelEntryModel entry) async {
    final user = ref.read(userProvider);
    if (user == null) return;
    await ref
        .read(fuelEntryRepositoryProvider)
        .deleteFuelEntry(entry.id, user.uid);
  }
}
