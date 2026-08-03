import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class UserAddress {
  final int? id;
  final String label;
  final String fullAddress;
  final bool isDefault;

  UserAddress({
    this.id,
    required this.label,
    required this.fullAddress,
    this.isDefault = false,
  });
}

class UserProvider extends ChangeNotifier {
  int? _userId;
  bool _isLoggedIn = false;
  bool _rememberMe = true;
  String _userName = "Aditya Pratama";
  String _membership = "Platinum Member";
  String _email = "aditya.pratama@email.com";
  String _phone = "+62 812 3456 7890";
  String _avatarUrl = "https://images.unsplash.com/photo-1534528741775-53994a69daeb"; // Mock avatar link
  String _role = "customer";

  final List<UserAddress> _addresses = [];
  int _selectedAddressIndex = 0;

  UserProvider() {
    _loadUserData();
  }

  // Getters
  int? get userId => _userId;
  bool get isLoggedIn => _isLoggedIn;
  bool get rememberMe => _rememberMe;
  String get userName => _userName;
  String get membership => _membership;
  String get email => _email;
  String get phone => _phone;
  String get avatarUrl => _avatarUrl;
  String get role => _role;
  List<UserAddress> get addresses => _addresses;
  int get selectedAddressIndex => _selectedAddressIndex;
  UserAddress get currentAddress {
    if (_addresses.isEmpty) {
      return UserAddress(label: "Belum Ada Alamat", fullAddress: "Silakan tambahkan alamat baru di profil.");
    }
    return _addresses[_selectedAddressIndex];
  }

  Future<void> _loadUserData() async {
    final dbHelper = DatabaseHelper.instance;
    final activeUser = await dbHelper.getActiveUser();
    
    if (activeUser != null) {
      _userId = activeUser['id'] as int;
      _userName = activeUser['name'] as String;
      _membership = activeUser['membership'] as String;
      _email = activeUser['email'] as String;
      _phone = activeUser['phone'] as String;
      _avatarUrl = activeUser['avatarUrl'] as String;
      _isLoggedIn = true;
      _rememberMe = (activeUser['rememberMe'] as int) == 1;
      _role = (activeUser['role'] as String?) ?? 'customer';

      await _loadAddresses();
    } else {
      // Load default user without logging in
      final defaultUser = await dbHelper.getUserByEmailOrPhone('aditya.pratama@email.com');
      if (defaultUser != null) {
        _userId = defaultUser['id'] as int;
        _userName = defaultUser['name'] as String;
        _membership = defaultUser['membership'] as String;
        _email = defaultUser['email'] as String;
        _phone = defaultUser['phone'] as String;
        _avatarUrl = defaultUser['avatarUrl'] as String;
        _isLoggedIn = false;
        _rememberMe = (defaultUser['rememberMe'] as int) == 1;
        _role = (defaultUser['role'] as String?) ?? 'customer';

        await _loadAddresses();
      }
    }
    notifyListeners();
  }

  Future<void> _loadAddresses() async {
    if (_userId != null) {
      final dbHelper = DatabaseHelper.instance;
      final dbAddresses = await dbHelper.getAddresses(_userId!);
      
      _addresses.clear();
      for (var addr in dbAddresses) {
        _addresses.add(UserAddress(
          id: addr['id'] as int,
          label: addr['label'] as String,
          fullAddress: addr['fullAddress'] as String,
          isDefault: (addr['isDefault'] as int) == 1,
        ));
      }

      // Set index to the default address, if any
      _selectedAddressIndex = 0;
      for (int i = 0; i < _addresses.length; i++) {
        if (_addresses[i].isDefault) {
          _selectedAddressIndex = i;
          break;
        }
      }
    }
  }

  // Setters & Methods
  void setRememberMe(bool value) async {
    _rememberMe = value;
    if (_userId != null) {
      await DatabaseHelper.instance.updateUserLoginStatus(_userId!, _isLoggedIn, _rememberMe);
    }
    notifyListeners();
  }

  Future<bool> login(String emailOrPhone, String password) async {
    final dbHelper = DatabaseHelper.instance;
    final user = await dbHelper.authenticateUser(emailOrPhone, password);
    
    if (user != null) {
      _userId = user['id'] as int;
      _userName = user['name'] as String;
      _membership = user['membership'] as String;
      _email = user['email'] as String;
      _phone = user['phone'] as String;
      _avatarUrl = user['avatarUrl'] as String;
      _isLoggedIn = true;
      _rememberMe = (user['rememberMe'] as int) == 1;
      _role = (user['role'] as String?) ?? 'customer';

      await dbHelper.updateUserLoginStatus(_userId!, true, _rememberMe);
      await _loadAddresses();
      notifyListeners();
      return true;
    }

    return false;
  }

  Future<bool> signUp({
    required String name,
    required String emailOrPhone,
    required String password,
    String role = 'customer',
  }) async {
    final dbHelper = DatabaseHelper.instance;
    final existing = await dbHelper.getUserByEmailOrPhone(emailOrPhone);
    if (existing != null) return false;

    final isEmail = emailOrPhone.contains('@');
    final email = isEmail ? emailOrPhone : '${emailOrPhone.replaceAll(' ', '')}@email.com';
    final phone = isEmail ? '+62 812 0000 0000' : emailOrPhone;

    final id = await dbHelper.registerUser({
      'name': name,
      'membership': role == 'vendor' ? 'Vendor' : 'Reguler Member',
      'email': email,
      'phone': phone,
      'avatarUrl': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
      'password': password,
      'isLoggedIn': 1,
      'rememberMe': 1,
      'role': role,
    });

    if (id > 0) {
      _userId = id;
      _userName = name;
      _membership = role == 'vendor' ? 'Vendor' : 'Reguler Member';
      _email = email;
      _phone = phone;
      _avatarUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb';
      _isLoggedIn = true;
      _rememberMe = true;
      _role = role;

      // Create a default address only for customers
      if (role == 'customer') {
        await dbHelper.insertAddress({
          'userId': _userId,
          'label': 'Rumah Utama',
          'fullAddress': 'Jl. Kebon Jeruk No. 12, Jakarta Barat',
          'isDefault': 1,
        });
      }

      await _loadAddresses();
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() async {
    if (_userId != null) {
      await DatabaseHelper.instance.updateUserLoginStatus(_userId!, false, _rememberMe);
    }
    _isLoggedIn = false;
    _userId = null;
    notifyListeners();
  }

  void selectAddress(int index) async {
    if (index >= 0 && index < _addresses.length) {
      _selectedAddressIndex = index;
      final addr = _addresses[index];
      if (_userId != null && addr.id != null) {
        await DatabaseHelper.instance.setDefaultAddress(_userId!, addr.id!);
      }
      await _loadAddresses();
      notifyListeners();
    }
  }

  Future<void> addAddress(String label, String addressText) async {
    if (_userId != null) {
      final isFirst = _addresses.isEmpty;
      final newId = await DatabaseHelper.instance.insertAddress({
        'userId': _userId,
        'label': label,
        'fullAddress': addressText,
        'isDefault': isFirst ? 1 : 0,
      });

      await _loadAddresses();
      notifyListeners();
    }
  }

  Future<void> removeAddress(int index) async {
    if (index != _selectedAddressIndex && index < _addresses.length) {
      final addr = _addresses[index];
      if (addr.id != null) {
        await DatabaseHelper.instance.deleteAddress(addr.id!);
      }
      
      _addresses.removeAt(index);
      if (_selectedAddressIndex > index) {
        _selectedAddressIndex--;
      }
      notifyListeners();
    }
  }
}
