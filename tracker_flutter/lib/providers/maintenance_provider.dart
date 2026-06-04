import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/maintenance_model.dart';
import '../data/repositories/maintenance_repository.dart';
import 'auth_provider.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => MaintenanceRepository(),
);

final maintenancesProvider = StreamProvider<List<MaintenanceModel>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(maintenanceRepositoryProvider).getMaintenances(user.uid);
});

final maintenancesByVehicleProvider =
    StreamProvider.family<List<MaintenanceModel>, String>((ref, vehicleId) {
  final user = ref.watch(userProvider);
  if (user == null) return const Stream.empty();
  return ref
      .watch(maintenanceRepositoryProvider)
      .getMaintenancesByVehicle(vehicleId, user.uid);
});
