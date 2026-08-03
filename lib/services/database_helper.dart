import 'dart:convert'; // For json encode/decode
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart'; // For web persistence
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  bool _webInitialized = false;

  DatabaseHelper._init();

  // In-memory Web Fallback Storage (Seeded Default Data)
  static final List<Map<String, dynamic>> _webUsers = [
    {
      'id': 1,
      'name': 'Aditya Pratama',
      'membership': 'Platinum Member',
      'email': 'aditya.pratama@email.com',
      'phone': '+62 812 3456 7890',
      'avatarUrl': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
      'password': 'password123',
      'isLoggedIn': 0,
      'rememberMe': 1,
      'role': 'customer',
    },
    {
      'id': 2,
      'name': 'Budi Laundry Owner',
      'membership': 'Vendor',
      'email': 'vendor@email.com',
      'phone': '+62 812 9999 9999',
      'avatarUrl': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e',
      'password': 'password123',
      'isLoggedIn': 0,
      'rememberMe': 1,
      'role': 'vendor',
    }
  ];

  static final List<Map<String, dynamic>> _webOutlets = [
    {
      'id': 1,
      'vendorId': 2,
      'name': 'CleanCloud Kebayoran',
      'address': 'Jl. Wijaya II No. 12, Kebayoran Baru, Jakarta Selatan',
      'openHours': '08:00 - 20:00',
    }
  ];

  static final List<Map<String, dynamic>> _webAddresses = [
    {
      'id': 1,
      'userId': 1,
      'label': 'Rumah Utama',
      'fullAddress': 'Jl. Semeru No. 22, Kebayoran Baru, Jakarta Selatan, 12120',
      'isDefault': 1,
    },
    {
      'id': 2,
      'userId': 1,
      'label': 'Kantor',
      'fullAddress': 'The Plaza Office Tower, Lt. 22, Jl. M.H. Thamrin, Jakarta, 10350',
      'isDefault': 0,
    }
  ];

  static final List<Map<String, dynamic>> _webServices = [
    {
      'id': 'kiloan',
      'name': 'Kiloan',
      'description': 'Cuci kering setrika per kilogram',
      'basePrice': 6000.0,
      'iconCodePoint': 0xe365, // Icons.local_laundry_service
    },
    {
      'id': 'satuan',
      'name': 'Satuan',
      'description': 'Dry cleaning jas, gaun, dll.',
      'basePrice': 15000.0,
      'iconCodePoint': 0xf122, // Icons.checkroom
    },
    {
      'id': 'sepatu',
      'name': 'Cuci Sepatu',
      'description': 'Deep clean sepatu kesayangan',
      'basePrice': 30000.0,
      'iconCodePoint': 0xe1e0, // Icons.directions_walk
    },
    {
      'id': 'karpet',
      'name': 'Karpet',
      'description': 'Bersih tuntas dari kotoran & debu',
      'basePrice': 50000.0,
      'iconCodePoint': 0xe378, // Icons.layers
    },
    {
      'id': 'helm',
      'name': 'Cuci Helm',
      'description': 'Cuci bersih luar dalam helm',
      'basePrice': 15000.0,
      'iconCodePoint': Icons.sports_motorsports.codePoint,
    },
    {
      'id': 'gorden',
      'name': 'Gorden',
      'description': 'Cuci dan setrika gorden',
      'basePrice': 20000.0,
      'iconCodePoint': Icons.window.codePoint,
    }
  ];

  static final List<Map<String, dynamic>> _webOrders = [
    {
      'id': 'FCC-92812',
      'userId': 1,
      'serviceName': 'Laundry Kiloan',
      'date': 'Oct 24, 2023',
      'totalPrice': 45000.0,
      'address': 'Jl. Semeru No. 22, Kebayoran Baru',
      'pickupTime': '10:00',
      'speed': 'reguler',
      'paymentMethod': 'QRIS',
      'status': 'Completed',
      'estimatedWeight': 5.0,
    },
    {
      'id': 'FCC-82714',
      'userId': 1,
      'serviceName': 'Dry Cleaning',
      'date': 'Oct 18, 2023',
      'totalPrice': 123000.0,
      'address': 'Jl. Semeru No. 22, Kebayoran Baru',
      'pickupTime': '14:00',
      'speed': 'kilat',
      'paymentMethod': 'GoPay',
      'status': 'Completed',
      'estimatedWeight': 3.0,
    },
    {
      'id': 'FCC-03223',
      'userId': 1,
      'serviceName': 'Bedding Set',
      'date': 'Oct 05, 2023',
      'totalPrice': 85000.0,
      'address': 'The Plaza Office Tower, Lt. 22',
      'pickupTime': '09:00',
      'speed': 'express',
      'paymentMethod': 'BCA Virtual Account',
      'status': 'Completed',
      'estimatedWeight': 1.0,
    }
  ];

  // Initialize Web Data persistence from SharedPreferences if on Web
  Future<void> _ensureWebInitialized() async {
    if (!kIsWeb || _webInitialized) return;
    _webInitialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load users
      final usersJson = prefs.getString('cc_web_users');
      if (usersJson != null) {
        _webUsers.clear();
        _webUsers.addAll(List<Map<String, dynamic>>.from(
            json.decode(usersJson).map((x) => Map<String, dynamic>.from(x))));
        
        // Ensure default role is present for old web users
        bool updated = false;
        for (var u in _webUsers) {
          if (!u.containsKey('role')) {
            u['role'] = u['id'] == 2 ? 'vendor' : 'customer';
            updated = true;
          }
        }

        // Ensure vendor user is seeded
        if (!_webUsers.any((u) => u['email'] == 'vendor@email.com')) {
          _webUsers.add({
            'id': 2,
            'name': 'Budi Laundry Owner',
            'membership': 'Vendor',
            'email': 'vendor@email.com',
            'phone': '+62 812 9999 9999',
            'avatarUrl': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e',
            'password': 'password123',
            'isLoggedIn': 0,
            'rememberMe': 1,
            'role': 'vendor',
          });
          updated = true;
        }
        if (updated) {
          await _saveWebUsers(prefs);
        }
      } else {
        await _saveWebUsers(prefs);
      }

      // Load addresses
      final addrJson = prefs.getString('cc_web_addresses');
      if (addrJson != null) {
        _webAddresses.clear();
        _webAddresses.addAll(List<Map<String, dynamic>>.from(
            json.decode(addrJson).map((x) => Map<String, dynamic>.from(x))));
      } else {
        await _saveWebAddresses(prefs);
      }

      // Load orders
      final ordersJson = prefs.getString('cc_web_orders');
      if (ordersJson != null) {
        _webOrders.clear();
        _webOrders.addAll(List<Map<String, dynamic>>.from(
            json.decode(ordersJson).map((x) => Map<String, dynamic>.from(x))));
      } else {
        await _saveWebOrders(prefs);
      }

      // Load outlets
      final outletsJson = prefs.getString('cc_web_outlets');
      if (outletsJson != null) {
        _webOutlets.clear();
        _webOutlets.addAll(List<Map<String, dynamic>>.from(
            json.decode(outletsJson).map((x) => Map<String, dynamic>.from(x))));
        
        if (!_webOutlets.any((o) => o['vendorId'] == 2)) {
          _webOutlets.add({
            'id': 1,
            'vendorId': 2,
            'name': 'CleanCloud Kebayoran',
            'address': 'Jl. Wijaya II No. 12, Kebayoran Baru, Jakarta Selatan',
            'openHours': '08:00 - 20:00',
          });
          await _saveWebOutlets(prefs);
        }
      } else {
        await _saveWebOutlets(prefs);
      }
    } catch (e) {
      debugPrint("Error initializing web storage: $e");
    }
  }

  Future<void> _saveWebUsers([SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await p.setString('cc_web_users', json.encode(_webUsers));
    } catch (e) {
      debugPrint("Error saving web users: $e");
    }
  }

  Future<void> _saveWebAddresses([SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await p.setString('cc_web_addresses', json.encode(_webAddresses));
    } catch (e) {
      debugPrint("Error saving web addresses: $e");
    }
  }

  Future<void> _saveWebOrders([SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await p.setString('cc_web_orders', json.encode(_webOrders));
    } catch (e) {
      debugPrint("Error saving web orders: $e");
    }
  }

  Future<void> _saveWebOutlets([SharedPreferences? prefs]) async {
    try {
      final p = prefs ?? await SharedPreferences.getInstance();
      await p.setString('cc_web_outlets', json.encode(_webOutlets));
    } catch (e) {
      debugPrint("Error saving web outlets: $e");
    }
  }

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on Web. Use in-memory web fallback.');
    }
    if (_database != null) return _database!;
    _database = await _initDB('cleancloud_laundry.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.insert('services', {
              'id': 'helm',
              'name': 'Cuci Helm',
              'description': 'Cuci bersih luar dalam helm',
              'basePrice': 15000.0,
              'iconCodePoint': Icons.sports_motorsports.codePoint,
            });
            await db.insert('services', {
              'id': 'gorden',
              'name': 'Gorden',
              'description': 'Cuci dan setrika gorden',
              'basePrice': 20000.0,
              'iconCodePoint': Icons.window.codePoint,
            });
          } catch (_) {}
        }
        if (oldVersion < 3) {
          try {
            await db.execute("ALTER TABLE users ADD COLUMN role TEXT DEFAULT 'customer'");
            await db.execute('''
              CREATE TABLE outlets (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                vendorId INTEGER NOT NULL,
                name TEXT NOT NULL,
                address TEXT NOT NULL,
                openHours TEXT NOT NULL,
                FOREIGN KEY (vendorId) REFERENCES users (id) ON DELETE CASCADE
              )
            ''');
            // Seed default vendor
            await db.insert('users', {
              'id': 2,
              'name': 'Budi Laundry Owner',
              'membership': 'Vendor',
              'email': 'vendor@email.com',
              'phone': '+62 812 9999 9999',
              'avatarUrl': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e',
              'password': 'password123',
              'isLoggedIn': 0,
              'rememberMe': 1,
              'role': 'vendor',
            });
            await db.insert('outlets', {
              'vendorId': 2,
              'name': 'CleanCloud Kebayoran',
              'address': 'Jl. Wijaya II No. 12, Kebayoran Baru, Jakarta Selatan',
              'openHours': '08:00 - 20:00',
            });
          } catch (_) {}
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Create users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        membership TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        avatarUrl TEXT NOT NULL,
        password TEXT NOT NULL,
        isLoggedIn INTEGER NOT NULL DEFAULT 0,
        rememberMe INTEGER NOT NULL DEFAULT 1,
        role TEXT NOT NULL DEFAULT 'customer'
      )
    ''');

    // 2. Create addresses table
    await db.execute('''
      CREATE TABLE addresses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        label TEXT NOT NULL,
        fullAddress TEXT NOT NULL,
        isDefault INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // 3. Create services table
    await db.execute('''
      CREATE TABLE services (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        basePrice REAL NOT NULL,
        iconCodePoint INTEGER NOT NULL
      )
    ''');

    // 4. Create orders table
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        userId INTEGER NOT NULL,
        serviceName TEXT NOT NULL,
        date TEXT NOT NULL,
        totalPrice REAL NOT NULL,
        address TEXT NOT NULL,
        pickupTime TEXT NOT NULL,
        speed TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        status TEXT NOT NULL,
        estimatedWeight REAL NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // 5. Create outlets table
    await db.execute('''
      CREATE TABLE outlets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vendorId INTEGER NOT NULL,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        openHours TEXT NOT NULL,
        FOREIGN KEY (vendorId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Seed Initial Data
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Seed default user (id = 1)
    await db.insert('users', {
      'id': 1,
      'name': 'Aditya Pratama',
      'membership': 'Platinum Member',
      'email': 'aditya.pratama@email.com',
      'phone': '+62 812 3456 7890',
      'avatarUrl': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
      'password': 'password123',
      'isLoggedIn': 0,
      'rememberMe': 1,
      'role': 'customer',
    });

    // Seed default vendor (id = 2)
    await db.insert('users', {
      'id': 2,
      'name': 'Budi Laundry Owner',
      'membership': 'Vendor',
      'email': 'vendor@email.com',
      'phone': '+62 812 9999 9999',
      'avatarUrl': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e',
      'password': 'password123',
      'isLoggedIn': 0,
      'rememberMe': 1,
      'role': 'vendor',
    });

    await db.insert('outlets', {
      'vendorId': 2,
      'name': 'CleanCloud Kebayoran',
      'address': 'Jl. Wijaya II No. 12, Kebayoran Baru, Jakarta Selatan',
      'openHours': '08:00 - 20:00',
    });

    // Seed default addresses
    await db.insert('addresses', {
      'userId': 1,
      'label': 'Rumah Utama',
      'fullAddress': 'Jl. Semeru No. 22, Kebayoran Baru, Jakarta Selatan, 12120',
      'isDefault': 1,
    });

    await db.insert('addresses', {
      'userId': 1,
      'label': 'Kantor',
      'fullAddress': 'The Plaza Office Tower, Lt. 22, Jl. M.H. Thamrin, Jakarta, 10350',
      'isDefault': 0,
    });

    // Seed default services
    final services = [
      {
        'id': 'kiloan',
        'name': 'Kiloan',
        'description': 'Cuci kering setrika per kilogram',
        'basePrice': 6000.0,
        'iconCodePoint': Icons.local_laundry_service.codePoint,
      },
      {
        'id': 'satuan',
        'name': 'Satuan',
        'description': 'Dry cleaning jas, gaun, dll.',
        'basePrice': 15000.0,
        'iconCodePoint': Icons.checkroom.codePoint,
      },
      {
        'id': 'sepatu',
        'name': 'Cuci Sepatu',
        'description': 'Deep clean sepatu kesayangan',
        'basePrice': 30000.0,
        'iconCodePoint': Icons.directions_walk.codePoint,
      },
      {
        'id': 'karpet',
        'name': 'Karpet',
        'description': 'Bersih tuntas dari kotoran & debu',
        'basePrice': 50000.0,
        'iconCodePoint': Icons.layers.codePoint,
      },
      {
        'id': 'helm',
        'name': 'Cuci Helm',
        'description': 'Cuci bersih luar dalam helm',
        'basePrice': 15000.0,
        'iconCodePoint': Icons.sports_motorsports.codePoint,
      },
      {
        'id': 'gorden',
        'name': 'Gorden',
        'description': 'Cuci dan setrika gorden',
        'basePrice': 20000.0,
        'iconCodePoint': Icons.window.codePoint,
      },
    ];

    for (var service in services) {
      await db.insert('services', service);
    }

    // Seed default orders
    final orders = [
      {
        'id': 'FCC-92812',
        'userId': 1,
        'serviceName': 'Laundry Kiloan',
        'date': 'Oct 24, 2023',
        'totalPrice': 45000.0,
        'address': 'Jl. Semeru No. 22, Kebayoran Baru',
        'pickupTime': '10:00',
        'speed': 'reguler',
        'paymentMethod': 'QRIS',
        'status': 'Completed',
        'estimatedWeight': 5.0,
      },
      {
        'id': 'FCC-82714',
        'userId': 1,
        'serviceName': 'Dry Cleaning',
        'date': 'Oct 18, 2023',
        'totalPrice': 123000.0,
        'address': 'Jl. Semeru No. 22, Kebayoran Baru',
        'pickupTime': '14:00',
        'speed': 'kilat',
        'paymentMethod': 'GoPay',
        'status': 'Completed',
        'estimatedWeight': 3.0,
      },
      {
        'id': 'FCC-03223',
        'userId': 1,
        'serviceName': 'Bedding Set',
        'date': 'Oct 05, 2023',
        'totalPrice': 85000.0,
        'address': 'The Plaza Office Tower, Lt. 22',
        'pickupTime': '09:00',
        'speed': 'express',
        'paymentMethod': 'BCA Virtual Account',
        'status': 'Completed',
        'estimatedWeight': 1.0,
      },
    ];

    for (var order in orders) {
      await db.insert('orders', order);
    }
  }

  // --- USER OPERATIONS ---
  Future<Map<String, dynamic>?> getActiveUser() async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      try {
        return _webUsers.firstWhere((u) => u['isLoggedIn'] == 1);
      } catch (_) {
        return null;
      }
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<Map<String, dynamic>?> authenticateUser(String emailOrPhone, String password) async {
    final input = emailOrPhone.trim().toLowerCase();
    final pwd = password.trim();

    if (kIsWeb) {
      await _ensureWebInitialized();
      try {
        return _webUsers.firstWhere((u) {
          final uEmail = u['email'].toString().trim().toLowerCase();
          final uPhone = u['phone'].toString().trim().replaceAll(' ', '');
          final uPwd = u['password'].toString().trim();
          return (uEmail == input || uPhone == input.replaceAll(' ', '')) && uPwd == pwd;
        });
      } catch (_) {
        return null;
      }
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: '(LOWER(email) = ? OR replace(phone, " ", "") = ?) AND password = ?',
      whereArgs: [input, input.replaceAll(' ', ''), pwd],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getUserByEmailOrPhone(String emailOrPhone) async {
    final input = emailOrPhone.trim().toLowerCase();

    if (kIsWeb) {
      await _ensureWebInitialized();
      try {
        return _webUsers.firstWhere((u) {
          final uEmail = u['email'].toString().trim().toLowerCase();
          final uPhone = u['phone'].toString().trim().replaceAll(' ', '');
          return uEmail == input || uPhone == input.replaceAll(' ', '');
        });
      } catch (_) {
        return null;
      }
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = ? OR replace(phone, " ", "") = ?',
      whereArgs: [input, input.replaceAll(' ', '')],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> registerUser(Map<String, dynamic> userMap) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      final mutableMap = Map<String, dynamic>.from(userMap);
      final newId = _webUsers.length + 1;
      mutableMap['id'] = newId;
      _webUsers.add(mutableMap);
      await _saveWebUsers();
      if (userMap['role'] == 'vendor') {
        _webOutlets.add({
          'id': _webOutlets.length + 1,
          'vendorId': newId,
          'name': '${userMap['name']} Laundry',
          'address': 'Alamat Toko Belum Diatur',
          'openHours': '08:00 - 20:00',
        });
        await _saveWebOutlets();
      }
      return newId;
    }
    final db = await instance.database;
    final id = await db.insert('users', userMap);
    if (userMap['role'] == 'vendor') {
      await db.insert('outlets', {
        'vendorId': id,
        'name': '${userMap['name']} Laundry',
        'address': 'Alamat Toko Belum Diatur',
        'openHours': '08:00 - 20:00',
      });
    }
    return id;
  }

  Future<int> updateUserLoginStatus(int userId, bool isLoggedIn, bool rememberMe) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      for (var u in _webUsers) {
        if (u['id'] == userId) {
          u['isLoggedIn'] = isLoggedIn ? 1 : 0;
          u['rememberMe'] = rememberMe ? 1 : 0;
          await _saveWebUsers();
          return 1;
        }
      }
      return 0;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      {
        'isLoggedIn': isLoggedIn ? 1 : 0,
        'rememberMe': rememberMe ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> updateUserProfile(int userId, Map<String, dynamic> updates) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      for (var u in _webUsers) {
        if (u['id'] == userId) {
          updates.forEach((key, val) {
            u[key] = val;
          });
          await _saveWebUsers();
          return 1;
        }
      }
      return 0;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      updates,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // --- ADDRESS OPERATIONS ---
  Future<List<Map<String, dynamic>>> getAddresses(int userId) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      final list = _webAddresses.where((a) => a['userId'] == userId).toList();
      list.sort((a, b) {
        final defA = a['isDefault'] as int;
        final defB = b['isDefault'] as int;
        return defB.compareTo(defA);
      });
      return list;
    }
    final db = await instance.database;
    return await db.query(
      'addresses',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'isDefault DESC, id ASC',
    );
  }

  Future<int> insertAddress(Map<String, dynamic> addressMap) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      final mutableMap = Map<String, dynamic>.from(addressMap);
      final newId = _webAddresses.length + 1;
      mutableMap['id'] = newId;
      _webAddresses.add(mutableMap);
      await _saveWebAddresses();
      return newId;
    }
    final db = await instance.database;
    return await db.insert('addresses', addressMap);
  }

  Future<int> deleteAddress(int addressId) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      _webAddresses.removeWhere((a) => a['id'] == addressId);
      await _saveWebAddresses();
      return 1;
    }
    final db = await instance.database;
    return await db.delete(
      'addresses',
      where: 'id = ?',
      whereArgs: [addressId],
    );
  }

  Future<void> setDefaultAddress(int userId, int addressId) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      for (var a in _webAddresses) {
        if (a['userId'] == userId) {
          a['isDefault'] = (a['id'] == addressId) ? 1 : 0;
        }
      }
      await _saveWebAddresses();
      return;
    }
    final db = await instance.database;
    await db.update(
      'addresses',
      {'isDefault': 0},
      where: 'userId = ?',
      whereArgs: [userId],
    );
    await db.update(
      'addresses',
      {'isDefault': 1},
      where: 'id = ?',
      whereArgs: [addressId],
    );
  }

  // --- SERVICE OPERATIONS ---
  Future<List<Map<String, dynamic>>> getServices() async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      return _webServices;
    }
    final db = await instance.database;
    return await db.query('services');
  }

  // --- ORDER OPERATIONS ---
  Future<List<Map<String, dynamic>>> getOrders(int userId) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      return _webOrders.where((o) => o['userId'] == userId).toList();
    }
    final db = await instance.database;
    return await db.query(
      'orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, id DESC',
    );
  }

  Future<int> insertOrder(Map<String, dynamic> orderMap) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      _webOrders.add(orderMap);
      await _saveWebOrders();
      return 1;
    }
    final db = await instance.database;
    return await db.insert('orders', orderMap);
  }

  Future<int> updateOrderStatus(String orderId, String status) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      for (var o in _webOrders) {
        if (o['id'] == orderId) {
          o['status'] = status;
          await _saveWebOrders();
          return 1;
        }
      }
      return 0;
    }
    final db = await instance.database;
    return await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // --- VENDOR OPERATIONS ---
  Future<List<Map<String, dynamic>>> getVendorOrders() async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      return _webOrders;
    }
    final db = await instance.database;
    return await db.query(
      'orders',
      orderBy: 'date DESC, id DESC',
    );
  }

  Future<Map<String, dynamic>?> getOutlet(int vendorId) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      try {
        return _webOutlets.firstWhere((o) => o['vendorId'] == vendorId);
      } catch (_) {
        return null;
      }
    }
    final db = await instance.database;
    final maps = await db.query(
      'outlets',
      where: 'vendorId = ?',
      whereArgs: [vendorId],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updateOutlet(int vendorId, Map<String, dynamic> updates) async {
    if (kIsWeb) {
      await _ensureWebInitialized();
      for (var o in _webOutlets) {
        if (o['vendorId'] == vendorId) {
          updates.forEach((key, val) {
            o[key] = val;
          });
          await _saveWebOutlets();
          return 1;
        }
      }
      return 0;
    }
    final db = await instance.database;
    return await db.update(
      'outlets',
      updates,
      where: 'vendorId = ?',
      whereArgs: [vendorId],
    );
  }
}
