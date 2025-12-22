import 'package:dio/dio.dart';
import 'package:Timesheet/data/models/api_response.dart';
import 'package:Timesheet/data/datasource/remote/api_service.dart';

class EmployeeRepository {
  final ApiService _apiService;

  static const int maxItems = 10;
  static const int prefetchDistance = 3;

  EmployeeRepository(this._apiService);

  Future<ApiResponseEmployee> getAllEmployees(int page) async {
    try {
      final response = await _apiService.getEmployees(page);
      return response;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<ApiResponseEmployee> searchEmployeesByName(
      String name,
      int cedisId,
      ) async {
    try {
      final response = await _apiService.searchEmployeeByName(name, cedisId);
      return response;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<ApiResponse> postAttendance(int employeeId) async {
    try {
      final response = await _apiService.postAttendance(employeeId);
      return response;
    } on DioException catch (e) {
      if (e.response != null && e.response!.data != null) {
        try {
          final errorResponse = ApiResponse.fromJson(e.response!.data);
          return errorResponse;
        } catch (_) {
          // Error generico
        }
      }

      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  void _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        break;
      case DioExceptionType.badResponse:
        break;
      case DioExceptionType.cancel:
        break;
      case DioExceptionType.unknown:
        break;
      default:
        break;
    }
  }
}