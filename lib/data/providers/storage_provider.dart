import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';

/// Storage Service - Equivalente a tu AppDataStore
class StorageService {
  static const String _keySelectedEmployeeId = 'selected_employee_id';
  static const String _keySelectedEmployeeName = 'selected_employee_name';
  static const String _keyLastCheckedId = 'last_checked_employee_id';
  static const String _keyLastCheckedName = 'last_checked_employee_name';
  static const String _keyLastCheckedTime = 'last_checked_timestamp';
  static const String _keyAttendanceDate = 'attendance_history_date';
  static const String _keyAttendanceList = 'attendance_history_list';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  /// ============================================
  /// EMPLEADO SELECCIONADO
  /// ============================================

  Future<void> saveSelectedEmployee(EmployeeModel? employee) async {
    print('💾 Guardando empleado seleccionado: ${employee?.nombreCompleto}');
    if (employee != null && employee.idEmpleado != null) {
      await _prefs.setInt(_keySelectedEmployeeId, employee.idEmpleado!);
      await _prefs.setString(_keySelectedEmployeeName, employee.nombreCompleto);
    } else {
      await _prefs.remove(_keySelectedEmployeeId);
      await _prefs.remove(_keySelectedEmployeeName);
    }
  }

  EmployeeModel? getSelectedEmployee() {
    final id = _prefs.getInt(_keySelectedEmployeeId);
    final name = _prefs.getString(_keySelectedEmployeeName);

    if (id != null && name != null) {
      return EmployeeModel(idEmpleado: id, nombreCompleto: name);
    }
    return null;
  }

  /// ============================================
  /// ÚLTIMO EMPLEADO CHECADO
  /// ============================================

  Future<void> saveLastCheckedEmployee(
      EmployeeModel? employee,
      String? time,
      ) async {
    print('💾 Guardando último checado: ${employee?.nombreCompleto} - $time');
    if (employee != null && time != null) {
      await _prefs.setInt(_keyLastCheckedId, employee.idEmpleado ?? 0);
      await _prefs.setString(_keyLastCheckedName, employee.nombreCompleto);
      await _prefs.setString(_keyLastCheckedTime, time);
    } else {
      await _prefs.remove(_keyLastCheckedId);
      await _prefs.remove(_keyLastCheckedName);
      await _prefs.remove(_keyLastCheckedTime);
    }
  }

  Map<String, dynamic>? getLastCheckedEmployee() {
    final id = _prefs.getInt(_keyLastCheckedId);
    final name = _prefs.getString(_keyLastCheckedName);
    final time = _prefs.getString(_keyLastCheckedTime);

    if (id != null && name != null && time != null) {
      return {
        'employee': EmployeeModel(idEmpleado: id, nombreCompleto: name),
        'time': time,
      };
    }
    return null;
  }

  /// ============================================
  /// HISTORIAL DE ASISTENCIAS DEL DÍA
  /// ============================================

  Future<void> addToTodayAttendance(
      EmployeeModel employee,
      String time,
      ) async {
    final today = _getTodayString();
    print('📝 Agregando al historial del día: $today');
    print('   - Empleado: ${employee.nombreCompleto}');
    print('   - Hora: $time');

    // Leer lista actual
    final storedDate = _prefs.getString(_keyAttendanceDate);
    final jsonList = _prefs.getString(_keyAttendanceList);

    List<AttendanceRecord> list = [];

    if (storedDate == today && jsonList != null && jsonList.isNotEmpty) {
      try {
        final decoded = json.decode(jsonList) as List;
        list = decoded.map((e) => AttendanceRecord.fromJson(e)).toList();
        print('   - Lista existente: ${list.length} elementos');
      } catch (e) {
        print('   ⚠️ Error parseando JSON existente: $e');
      }
    } else {
      print('   - Creando nueva lista para hoy');
    }

    // Agregar nuevo registro
    list.add(AttendanceRecord(
      employeeId: employee.idEmpleado ?? 0,
      employeeName: employee.nombreCompleto,
      time: time,
    ));

    // Guardar
    final encoded = json.encode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyAttendanceDate, today);
    await _prefs.setString(_keyAttendanceList, encoded);

    print('✅ Guardado. Total registros: ${list.length}');
  }

  List<AttendanceRecord> getTodayAttendanceHistory() {
    final today = _getTodayString();
    final storedDate = _prefs.getString(_keyAttendanceDate);
    final jsonList = _prefs.getString(_keyAttendanceList);

    print('🔍 Obteniendo historial - Hoy: $today, Almacenado: $storedDate');

    if (storedDate == today && jsonList != null && jsonList.isNotEmpty) {
      try {
        final decoded = json.decode(jsonList) as List;
        final list = decoded.map((e) => AttendanceRecord.fromJson(e)).toList();
        print('✅ Historial cargado: ${list.length} registros');
        return list;
      } catch (e) {
        print('❌ Error deserializando historial: $e');
        return [];
      }
    }

    print('⚠️ No hay historial para hoy o fechas no coinciden');
    return [];
  }

  Future<void> clearOldAttendanceIfNeeded() async {
    final today = _getTodayString();
    final stored = _prefs.getString(_keyAttendanceDate);

    print('🧹 Verificando historial antiguo - Hoy: $today, Almacenado: $stored');

    if (stored != null && stored != today) {
      await _prefs.remove(_keyAttendanceDate);
      await _prefs.remove(_keyAttendanceList);
      print('✅ Historial antiguo eliminado');
    } else {
      print('ℹ️ Historial es actual, no se elimina');
    }
  }

  String _getTodayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

/// Provider de SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences debe ser inicializado en main.dart');
});

/// Provider de StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StorageService(prefs);
});

/// Provider para el empleado seleccionado (con persistencia)
final persistedSelectedEmployeeProvider = StateProvider<EmployeeModel?>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.getSelectedEmployee();
});

/// Provider para el último empleado checado
final lastCheckedEmployeeProvider = StateProvider<Map<String, dynamic>?>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.getLastCheckedEmployee();
});

/// Provider para el historial del día
final todayAttendanceProvider = StateProvider<List<AttendanceRecord>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.getTodayAttendanceHistory();
});