import 'package:flutter/material.dart';
import '../models/warehouse_user.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

enum DateFilter { today, tomorrow, week, custom }

class AppProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  // State
  WarehouseUser? _currentUser;
  List<WarehouseUser> _users = [];
  List<Order> _orders = [];
  Order? _selectedOrder;
  bool _isLoading = false;
  String? _error;
  ThemeMode _themeMode = ThemeMode.light;

  // Date filter state
  DateFilter _dateFilter = DateFilter.today;
  DateTime _customStartDate = DateTime.now();
  DateTime _customEndDate = DateTime.now();

  // Getters
  WarehouseUser? get currentUser => _currentUser;
  List<WarehouseUser> get users => _users;
  List<Order> get orders => _orders;
  Order? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ThemeMode get themeMode => _themeMode;
  bool get isLoggedIn => _currentUser != null;
  DateFilter get dateFilter => _dateFilter;
  DateTime get customStartDate => _customStartDate;
  DateTime get customEndDate => _customEndDate;

  // Date range based on filter
  DateTime get filterStartDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_dateFilter) {
      case DateFilter.today:
        return today;
      case DateFilter.tomorrow:
        return today.add(const Duration(days: 1));
      case DateFilter.week:
        return today;
      case DateFilter.custom:
        return _customStartDate;
    }
  }

  DateTime get filterEndDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_dateFilter) {
      case DateFilter.today:
        return today;
      case DateFilter.tomorrow:
        return today.add(const Duration(days: 1));
      case DateFilter.week:
        return today.add(const Duration(days: 7));
      case DateFilter.custom:
        return _customEndDate;
    }
  }

  // Filtered orders by status
  List<Order> get pendingOrders =>
      _orders.where((o) => o.warehouseStatus == OrderStatus.pendiente).toList();

  List<Order> get preparedOrders =>
      _orders.where((o) => o.warehouseStatus == OrderStatus.preparado).toList();

  List<Order> get deliveredOrders =>
      _orders.where((o) => o.warehouseStatus == OrderStatus.entregado).toList();

  // Initialize - check for saved user
  Future<void> initialize() async {
    _currentUser = await _authService.getCurrentUser();
    notifyListeners();
  }

  // Load warehouse users
  Future<void> loadUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await _apiService.getWarehouseUsers();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Login
  Future<bool> login(WarehouseUser user) async {
    try {
      await _authService.saveUser(user);
      _currentUser = user;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al iniciar sesión';
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _orders = [];
    _selectedOrder = null;
    notifyListeners();
  }

  // Set date filter
  void setDateFilter(DateFilter filter) {
    _dateFilter = filter;
    notifyListeners();
    loadOrders();
  }

  // Set custom date range
  void setCustomDateRange(DateTime start, DateTime end) {
    _customStartDate = start;
    _customEndDate = end;
    _dateFilter = DateFilter.custom;
    notifyListeners();
    loadOrders();
  }

  // Load orders
  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final startDate = filterStartDate.toIso8601String().split('T')[0];
      final endDate = filterEndDate.toIso8601String().split('T')[0];

      _orders = await _apiService.getOrders(
        startDate: startDate,
        endDate: endDate,
      );

      // Sort by scheduled time
      _orders.sort((a, b) {
        final aTime = a.scheduledTime ?? '99:99';
        final bTime = b.scheduledTime ?? '99:99';
        return aTime.compareTo(bTime);
      });
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load order detail
  Future<void> loadOrderDetail(int installationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedOrder = await _apiService.getOrderDetail(installationId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Mark as prepared
  Future<bool> markAsPrepared(int installationId) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedOrder = await _apiService.markAsPrepared(
        installationId,
        _currentUser!.id,
      );

      // Update local state
      final index = _orders.indexWhere((o) => o.installationId == installationId);
      if (index >= 0) {
        _orders[index] = updatedOrder;
      }

      if (_selectedOrder?.installationId == installationId) {
        _selectedOrder = updatedOrder;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mark as delivered
  Future<bool> markAsDelivered(int installationId) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedOrder = await _apiService.markAsDelivered(
        installationId,
        _currentUser!.id,
      );

      // Update local state
      final index = _orders.indexWhere((o) => o.installationId == installationId);
      if (index >= 0) {
        _orders[index] = updatedOrder;
      }

      if (_selectedOrder?.installationId == installationId) {
        _selectedOrder = updatedOrder;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Toggle theme
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
