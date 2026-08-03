import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class VendorProvider extends ChangeNotifier {
  Map<String, dynamic>? _outlet;
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;

  // Getters
  Map<String, dynamic>? get outlet => _outlet;
  List<Map<String, dynamic>> get orders => _orders;
  bool get isLoading => _isLoading;

  double get totalEarnings {
    double total = 0.0;
    for (var order in _orders) {
      if (order['status'] == 'Completed' || order['status'] == 'Delivered') {
        final price = order['totalPrice'];
        if (price is num) {
          total += price.toDouble();
        }
      }
    }
    return total;
  }

  int get pendingOrdersCount =>
      _orders.where((o) => o['status']?.toString().toLowerCase() == 'pending').length;

  int get processingOrdersCount => _orders.where((o) {
        final status = o['status']?.toString().toLowerCase() ?? '';
        return status == 'picked up' || status == 'washing' || status == 'ready';
      }).length;

  Future<void> refreshVendorData(int vendorId) async {
    _isLoading = true;
    notifyListeners();

    final dbHelper = DatabaseHelper.instance;
    _outlet = await dbHelper.getOutlet(vendorId);
    _orders = await dbHelper.getVendorOrders();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> acceptOrder(String orderId) async {
    final dbHelper = DatabaseHelper.instance;
    final success = await dbHelper.updateOrderStatus(orderId, 'Picked Up') > 0;
    if (success) {
      // update local list
      _orders = _orders.map((o) {
        if (o['id'] == orderId) {
          final updated = Map<String, dynamic>.from(o);
          updated['status'] = 'Picked Up';
          return updated;
        }
        return o;
      }).toList();
      notifyListeners();
    }
    return success;
  }

  Future<bool> rejectOrder(String orderId) async {
    final dbHelper = DatabaseHelper.instance;
    final success = await dbHelper.updateOrderStatus(orderId, 'Rejected') > 0;
    if (success) {
      _orders = _orders.map((o) {
        if (o['id'] == orderId) {
          final updated = Map<String, dynamic>.from(o);
          updated['status'] = 'Rejected';
          return updated;
        }
        return o;
      }).toList();
      notifyListeners();
    }
    return success;
  }

  Future<bool> updateStatus(String orderId, String newStatus) async {
    final dbHelper = DatabaseHelper.instance;
    final success = await dbHelper.updateOrderStatus(orderId, newStatus) > 0;
    if (success) {
      _orders = _orders.map((o) {
        if (o['id'] == orderId) {
          final updated = Map<String, dynamic>.from(o);
          updated['status'] = newStatus;
          return updated;
        }
        return o;
      }).toList();
      notifyListeners();
    }
    return success;
  }

  Future<bool> updateOutletProfile({
    required int vendorId,
    required String name,
    required String address,
    required String openHours,
  }) async {
    final dbHelper = DatabaseHelper.instance;
    final updates = {
      'name': name,
      'address': address,
      'openHours': openHours,
    };
    final success = await dbHelper.updateOutlet(vendorId, updates) > 0;
    if (success) {
      if (_outlet != null) {
        _outlet = Map<String, dynamic>.from(_outlet!);
        _outlet!['name'] = name;
        _outlet!['address'] = address;
        _outlet!['openHours'] = openHours;
      } else {
        _outlet = {
          'vendorId': vendorId,
          'name': name,
          'address': address,
          'openHours': openHours,
        };
      }
      notifyListeners();
    }
    return success;
  }
}
