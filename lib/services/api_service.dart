import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/warehouse_user.dart';
import '../models/order.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Add logging interceptor for debugging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  // Get warehouse users list
  Future<List<WarehouseUser>> getWarehouseUsers() async {
    try {
      final response = await _dio.get('/warehouse/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => WarehouseUser.fromJson(json)).toList();
      }
      throw Exception('Error al cargar usuarios');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get orders by date
  Future<List<Order>> getOrders({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        '/warehouse/orders',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Order.fromJson(json)).toList();
      }
      throw Exception('Error al cargar pedidos');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get order detail
  Future<Order> getOrderDetail(int installationId) async {
    try {
      final response = await _dio.get('/warehouse/orders/$installationId');
      if (response.statusCode == 200) {
        return Order.fromJson(response.data);
      }
      throw Exception('Error al cargar detalle del pedido');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Mark order as prepared
  Future<Order> markAsPrepared(int installationId, int userId) async {
    try {
      final response = await _dio.patch(
        '/warehouse/orders/$installationId/prepare',
        data: {'user_id': userId},
      );
      if (response.statusCode == 200) {
        return Order.fromJson(response.data);
      }
      throw Exception('Error al marcar como preparado');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Mark order as delivered
  Future<Order> markAsDelivered(int installationId, int userId) async {
    try {
      final response = await _dio.patch(
        '/warehouse/orders/$installationId/deliver',
        data: {'user_id': userId},
      );
      if (response.statusCode == 200) {
        return Order.fromJson(response.data);
      }
      throw Exception('Error al marcar como entregado');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado. Verifica tu conexión.';
      case DioExceptionType.connectionError:
        return 'Error de conexión. Verifica tu internet.';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 401) {
          return 'No autorizado. Inicia sesión nuevamente.';
        } else if (e.response?.statusCode == 404) {
          return 'Recurso no encontrado.';
        } else if (e.response?.statusCode != null && e.response!.statusCode! >= 500) {
          return 'Error del servidor. Intenta más tarde.';
        }
        return e.response?.data?['detail'] ?? 'Error desconocido';
      default:
        return 'Error: ${e.message}';
    }
  }
}
