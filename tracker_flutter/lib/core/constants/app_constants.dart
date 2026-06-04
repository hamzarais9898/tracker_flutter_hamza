class AppConstants {
  AppConstants._();

  static const String appName = 'TrackerFlutter';

  // Firestore collections
  static const String colUsers = 'users';
  static const String colVehicles = 'vehicles';
  static const String colFuelEntries = 'fuel_entries';
  static const String colMaintenances = 'maintenances';
  static const String colMaintenanceCategories = 'maintenance_categories';

  // Firestore field names
  static const String fieldUserId = 'userId';
  static const String fieldVehicleId = 'vehicleId';
  static const String fieldDate = 'date';
  static const String fieldAmount = 'amount';
  static const String fieldLiters = 'liters';
  static const String fieldMileage = 'mileage';
  static const String fieldCategoryId = 'categoryId';

  // Date format
  static const String monthFormat = 'yyyy-MM';
  static const String displayDateFormat = 'dd/MM/yyyy';
  static const String displayMonthFormat = 'MMM yyyy';
}
