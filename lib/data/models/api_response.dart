import 'employee_model.dart';

/// Respuesta genérica de la API - MANUAL
class ApiResponse {
  final bool? success;
  final String message;
  final dynamic data;

  ApiResponse({
    this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'],
      message: json['message'] ?? '',
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
    };
  }
}

/// Respuesta para empleados con paginación - MANUAL
class ApiResponseEmployee {
  final String? prev;
  final int next;
  final int count;
  final List<EmployeeModel> data;
  final String message;

  ApiResponseEmployee({
    this.prev,
    required this.next,
    required this.count,
    required this.data,
    required this.message,
  });

  factory ApiResponseEmployee.fromJson(Map<String, dynamic> json) {
    var dataList = json['data'] as List? ?? [];
    List<EmployeeModel> employees = dataList
        .map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return ApiResponseEmployee(
      prev: json['prev']?.toString(),
      next: json['next'] ?? 0,
      count: json['count'] ?? 0,
      data: employees,
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prev': prev,
      'next': next,
      'count': count,
      'data': data.map((e) => e.toJson()).toList(),
      'message': message,
    };
  }
}