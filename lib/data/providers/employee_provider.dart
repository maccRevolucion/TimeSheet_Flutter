import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:Timesheet/data/models/employee_model.dart';
import 'package:Timesheet/data/models/api_response.dart';
import 'package:Timesheet/data/datasource/remote/api_service.dart';
import 'package:Timesheet/data/repositories/employee_repository.dart';
import 'package:Timesheet/data/providers/storage_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

/// ============================================
/// PROVIDERS DE DEPENDENCIAS (Equivalente a Hilt modules)
/// ============================================

/// Provider de Dio (singleton)
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.addAll([
    LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ),
  ]);
});

/// Provider de ApiService
final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

/// Provider de Repository
final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return EmployeeRepository(apiService);
});

/// ============================================
/// STATE NOTIFIER (Equivalente a tu ViewModel)
/// ============================================

/// Estado de la lista de empleados
class EmployeeListState {
  final List<EmployeeModel> employees;
  final bool isLoading;
  final bool hasMore;
  final int currentPage;
  final String? error;

  EmployeeListState({
    this.employees = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.error,
  });

  EmployeeListState copyWith({
    List<EmployeeModel>? employees,
    bool? isLoading,
    bool? hasMore,
    int? currentPage,
    String? error,
  }) {
    return EmployeeListState(
      employees: employees ?? this.employees,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

/// StateNotifier para manejar la lista de empleados (EQUIVALENTE A TU VIEWMODEL)
class EmployeeListNotifier extends StateNotifier<EmployeeListState> {
  final EmployeeRepository _repository;

  EmployeeListNotifier(this._repository) : super(EmployeeListState());

  Future<void> loadEmployees({bool refresh = false}) async {
    if (state.isLoading) return;
    if (!state.hasMore && !refresh) return;

    try {
      // Si es refresh, reiniciar
      if (refresh) {
        state = EmployeeListState(isLoading: true);
      } else {
        state = state.copyWith(isLoading: true, error: null);
      }

      final page = refresh ? 1 : state.currentPage;
      final response = await _repository.getAllEmployees(page);

      final newEmployees = refresh
          ? response.data
          : [...state.employees, ...response.data];

      state = state.copyWith(
        employees: newEmployees,
        isLoading: false,
        hasMore: response.next > 0,
        currentPage: page + 1,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

/// Provider del StateNotifier
final employeeListProvider =
StateNotifierProvider<EmployeeListNotifier, EmployeeListState>((ref) {
  final repository = ref.watch(employeeRepositoryProvider);
  return EmployeeListNotifier(repository);
});

/// ============================================
/// BÚSQUEDA DE EMPLEADOS
/// ============================================

/// Estado de búsqueda
class SearchState {
  final List<EmployeeModel> results;
  final bool isSearching;
  final String? error;

  SearchState({
    this.results = const [],
    this.isSearching = false,
    this.error,
  });

  SearchState copyWith({
    List<EmployeeModel>? results,
    bool? isSearching,
    String? error,
  }) {
    return SearchState(
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      error: error,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final EmployeeRepository _repository;

  SearchNotifier(this._repository) : super(SearchState());

  Future<void> search(String query, int cedisId) async {
    if (query.isEmpty) {
      state = SearchState();
      return;
    }

    state = state.copyWith(isSearching: true, error: null);

    try {
      final response = await _repository.searchEmployeesByName(query, cedisId);
      state = state.copyWith(
        results: response.data,
        isSearching: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        error: e.toString(),
      );
    }
  }

  void clear() {
    state = SearchState();
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final repository = ref.watch(employeeRepositoryProvider);
  return SearchNotifier(repository);
});

final selectedEmployeeProvider =
StateProvider<EmployeeModel?>((ref) => null);

class AttendanceNotifier extends StateNotifier<AsyncValue<ApiResponse?>> {
  final EmployeeRepository _repository;
  final Ref _ref;

  AttendanceNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> postAttendance(int employeeId) async {
    state = const AsyncValue.loading();
    try {
      final response = await _repository.postAttendance(employeeId);
      state = AsyncValue.data(response);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

final attendanceProvider =
StateNotifierProvider<AttendanceNotifier, AsyncValue<ApiResponse?>>((ref) {
  final repository = ref.watch(employeeRepositoryProvider);
  return AttendanceNotifier(repository, ref);
});