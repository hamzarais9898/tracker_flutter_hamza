import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/vehicles/vehicle_list_screen.dart';
import '../../presentation/screens/vehicles/add_vehicle_screen.dart';
import '../../presentation/screens/fuel/fuel_entry_list_screen.dart';
import '../../presentation/screens/fuel/add_fuel_entry_screen.dart';
import '../../presentation/screens/maintenance/maintenance_list_screen.dart';
import '../../presentation/screens/maintenance/add_maintenance_screen.dart';
import '../../presentation/screens/categories/maintenance_category_list_screen.dart';
import '../../presentation/screens/categories/add_maintenance_category_screen.dart';
import '../../presentation/widgets/main_shell.dart';
import '../../providers/auth_provider.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const dashboard = '/dashboard';
  static const vehicles = '/vehicles';
  static const addVehicle = '/vehicles/add';
  static const editVehicle = '/vehicles/edit/:id';
  static const fuelEntries = '/fuel';
  static const addFuelEntry = '/fuel/add';
  static const maintenances = '/maintenance';
  static const addMaintenance = '/maintenance/add';
  static const maintenanceCategories = '/categories';
  static const addMaintenanceCategory = '/categories/add';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoading = authState.isLoading;

      if (isLoading) return null;

      final onLoginPage = state.matchedLocation == AppRoutes.login;

      if (!isLoggedIn && !onLoginPage) return AppRoutes.login;
      if (isLoggedIn && onLoginPage) return AppRoutes.dashboard;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Shell for bottom nav bar
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.vehicles,
            name: 'vehicles',
            builder: (context, state) => const VehicleListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'addVehicle',
                builder: (context, state) => const AddVehicleScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                name: 'editVehicle',
                builder: (context, state) {
                  final vehicleId = state.pathParameters['id']!;
                  return AddVehicleScreen(vehicleId: vehicleId);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.fuelEntries,
            name: 'fuelEntries',
            builder: (context, state) => const FuelEntryListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'addFuelEntry',
                builder: (context, state) => const AddFuelEntryScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.maintenances,
            name: 'maintenances',
            builder: (context, state) => const MaintenanceListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'addMaintenance',
                builder: (context, state) => const AddMaintenanceScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.maintenanceCategories,
            name: 'maintenanceCategories',
            builder: (context, state) => const MaintenanceCategoryListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'addMaintenanceCategory',
                builder: (context, state) =>
                    const AddMaintenanceCategoryScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable: ${state.error}'),
      ),
    ),
  );
});
