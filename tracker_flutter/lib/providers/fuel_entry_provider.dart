import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/fuel_entry_model.dart';
import '../data/repositories/fuel_entry_repository.dart';
import 'auth_provider.dart';

final fuelEntryRepositoryProvider = Provider<FuelEntryRepository>(
  (ref) => FuelEntryRepository(),
);

final fuelEntriesProvider = StreamProvider<List<FuelEntryModel>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(fuelEntryRepositoryProvider).getFuelEntries(user.uid);
});

final fuelEntriesByVehicleProvider =
    StreamProvider.family<List<FuelEntryModel>, String>((ref, vehicleId) {
  final user = ref.watch(userProvider);
  if (user == null) return const Stream.empty();
  return ref
      .watch(fuelEntryRepositoryProvider)
      .getFuelEntriesByVehicle(vehicleId, user.uid);
});
