import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/vehicle_model.dart';
import '../data/repositories/vehicle_repository.dart';
import 'auth_provider.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => VehicleRepository(),
);

final vehiclesProvider = StreamProvider<List<VehicleModel>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(vehicleRepositoryProvider).getVehicles(user.uid);
});
