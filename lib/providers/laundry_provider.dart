import 'dart:async';
import 'package:flutter/material.dart';
import '../services/database_helper.dart';

enum ServiceSpeed { reguler, kilat, express }

class LaundryService {
  final String id;
  final String name;
  final String description;
  final double basePrice;
  final IconData icon;

  LaundryService({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.icon,
  });
}

class LaundryOrder {
  final String id;
  final String serviceName;
  final String date;
  final double totalPrice;
  final String address;
  final String pickupTime;
  final ServiceSpeed speed;
  final String paymentMethod;
  String status; // 'Pickup' | 'Process' | 'Delivery' | 'Completed'
  final double estimatedWeight;

  LaundryOrder({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.totalPrice,
    required this.address,
    required this.pickupTime,
    required this.speed,
    required this.paymentMethod,
    this.status = 'Pickup',
    required this.estimatedWeight,
  });
}

class LaundryProvider extends ChangeNotifier {
  final List<LaundryService> _services = [];
  final List<LaundryOrder> _history = [];
  
  int? _userId;

  // Active Order State
  LaundryOrder? _activeOrder;
  
  // Pending Order Details (used during booking creation)
  LaundryService? _selectedService;
  String _selectedDate = "Besok";
  String _selectedTime = "09:00 - 11:00";
  ServiceSpeed _selectedSpeed = ServiceSpeed.reguler;
  double _estimatedWeight = 5.0; // in kg or units
  String _selectedPaymentMethod = "QRIS";

  Timer? _statusTimer;

  LaundryProvider() {
    _loadData();
  }

  // Getters
  List<LaundryService> get services => _services;
  List<LaundryOrder> get history => _history;
  LaundryOrder? get activeOrder => _activeOrder;
  
  LaundryService? get selectedService => _selectedService;
  String get selectedDate => _selectedDate;
  String get selectedTime => _selectedTime;
  ServiceSpeed get selectedSpeed => _selectedSpeed;
  double get estimatedWeight => _estimatedWeight;
  String get selectedPaymentMethod => _selectedPaymentMethod;

  // Pricing calculations
  double get serviceSpeedCost {
    switch (_selectedSpeed) {
      case ServiceSpeed.reguler:
        return 4000;
      case ServiceSpeed.kilat:
        return 8000;
      case ServiceSpeed.express:
        return 12000;
    }
  }

  double get baseServiceCost {
    if (_selectedService == null) return 0;
    return _selectedService!.basePrice * _estimatedWeight;
  }

  double get deliveryFee => 5000;

  double get totalOrderCost {
    return baseServiceCost + serviceSpeedCost + deliveryFee;
  }

  Future<void> _loadData() async {
    final dbHelper = DatabaseHelper.instance;
    
    // Load services
    final dbServices = await dbHelper.getServices();
    _services.clear();
    for (var s in dbServices) {
      _services.add(LaundryService(
        id: s['id'] as String,
        name: s['name'] as String,
        description: s['description'] as String,
        basePrice: s['basePrice'] as double,
        icon: IconData(s['iconCodePoint'] as int, fontFamily: 'MaterialIcons'),
      ));
    }
    
    // Select the first service as default
    if (_services.isNotEmpty) {
      _selectedService = _services.first;
    }

    // Load active user session to fetch their orders
    final activeUser = await dbHelper.getActiveUser();
    if (activeUser != null) {
      _userId = activeUser['id'] as int;
      await _loadOrders();
    } else {
      // Fallback: Default to user 1
      _userId = 1;
      await _loadOrders();
    }
    notifyListeners();
  }

  Future<void> _loadOrders() async {
    if (_userId == null) return;
    
    final dbOrders = await DatabaseHelper.instance.getOrders(_userId!);
    _history.clear();
    _activeOrder = null;

    for (var o in dbOrders) {
      final speedStr = o['speed'] as String;
      ServiceSpeed speed = ServiceSpeed.reguler;
      if (speedStr == 'kilat') {
        speed = ServiceSpeed.kilat;
      } else if (speedStr == 'express') {
        speed = ServiceSpeed.express;
      }

      final status = o['status'] as String;
      final order = LaundryOrder(
        id: o['id'] as String,
        serviceName: o['serviceName'] as String,
        date: o['date'] as String,
        totalPrice: o['totalPrice'] as double,
        address: o['address'] as String,
        pickupTime: o['pickupTime'] as String,
        speed: speed,
        paymentMethod: o['paymentMethod'] as String,
        status: status,
        estimatedWeight: o['estimatedWeight'] as double,
      );

      if (status != 'Completed') {
        _activeOrder = order;
      } else {
        _history.add(order);
      }
    }
    
    if (_activeOrder != null) {
      _startTrackingSimulation();
    }
  }

  Future<void> refreshDataForUser(int userId) async {
    _userId = userId;
    await _loadOrders();
    notifyListeners();
  }

  // Setters for Booking Form
  void selectService(LaundryService service) {
    _selectedService = service;
    notifyListeners();
  }

  void updateSchedule(String date, String time) {
    _selectedDate = date;
    _selectedTime = time;
    notifyListeners();
  }

  void updateSpeed(ServiceSpeed speed) {
    _selectedSpeed = speed;
    notifyListeners();
  }

  void updateWeight(double weight) {
    if (weight > 0) {
      _estimatedWeight = weight;
      notifyListeners();
    }
  }

  void selectPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  // Actions
  void placeOrder(String address) async {
    if (_userId == null) {
      final activeUser = await DatabaseHelper.instance.getActiveUser();
      _userId = activeUser != null ? activeUser['id'] as int : 1;
    }

    final orderId = "FCC-${10000 + _history.length + (_activeOrder != null ? 1 : 0) + 1}";
    final dateStr = "Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}";
    
    final newOrder = LaundryOrder(
      id: orderId,
      serviceName: _selectedService?.name ?? "Laundry Layanan",
      date: dateStr,
      totalPrice: totalOrderCost,
      address: address,
      pickupTime: "$_selectedDate, $_selectedTime",
      speed: _selectedSpeed,
      paymentMethod: _selectedPaymentMethod,
      status: 'Pickup',
      estimatedWeight: _estimatedWeight,
    );

    _activeOrder = newOrder;
    notifyListeners();

    // Insert into database
    await DatabaseHelper.instance.insertOrder({
      'id': orderId,
      'userId': _userId,
      'serviceName': _selectedService?.name ?? "Laundry Layanan",
      'date': dateStr,
      'totalPrice': totalOrderCost,
      'address': address,
      'pickupTime': "$_selectedDate, $_selectedTime",
      'speed': _selectedSpeed.name,
      'paymentMethod': _selectedPaymentMethod,
      'status': 'Pickup',
      'estimatedWeight': _estimatedWeight,
    });

    _startTrackingSimulation();
  }

  void _startTrackingSimulation() {
    _statusTimer?.cancel();
    
    // Status Flow: Pickup -> Process -> Delivery -> Completed
    // In this simulation, each step takes 15 seconds so the user can see it in real-time.
    _statusTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      if (_activeOrder == null) {
        timer.cancel();
        return;
      }

      String currentStatus = _activeOrder!.status;
      String nextStatus = currentStatus;

      if (currentStatus == 'Pickup') {
        nextStatus = 'Process';
      } else if (currentStatus == 'Process') {
        nextStatus = 'Delivery';
      } else if (currentStatus == 'Delivery') {
        nextStatus = 'Completed';
      }

      _activeOrder!.status = nextStatus;
      await DatabaseHelper.instance.updateOrderStatus(_activeOrder!.id, nextStatus);

      if (nextStatus == 'Completed') {
        _history.insert(0, _activeOrder!);
        _activeOrder = null;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  void cancelActiveOrder() async {
    _statusTimer?.cancel();
    if (_activeOrder != null) {
      await DatabaseHelper.instance.updateOrderStatus(_activeOrder!.id, 'Cancelled');
    }
    _activeOrder = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }
}
