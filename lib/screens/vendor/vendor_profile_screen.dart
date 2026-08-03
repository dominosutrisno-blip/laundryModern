import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/vendor_provider.dart';
import '../../theme/app_theme.dart';
import '../login_screen.dart';

class VendorProfileScreen extends StatefulWidget {
  const VendorProfileScreen({super.key});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _hoursController;
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final vendor = Provider.of<VendorProvider>(context, listen: false).outlet;
    _nameController = TextEditingController(text: vendor?['name'] ?? '');
    _hoursController = TextEditingController(text: vendor?['openHours'] ?? '08:00 - 20:00');
    _addressController = TextEditingController(text: vendor?['address'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hoursController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = Provider.of<UserProvider>(context, listen: false);
      final vendor = Provider.of<VendorProvider>(context, listen: false);
      if (user.userId != null) {
        final success = await vendor.updateOutletProfile(
          vendorId: user.userId!,
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          openHours: _hoursController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(success ? 'Profil outlet berhasil disimpan!' : 'Gagal menyimpan profil.'),
              backgroundColor: success ? Colors.green : Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Profil Outlet & Vendor'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Vendor User Profile Card
            _buildVendorCard(userProvider),
            const SizedBox(height: 24),

            // Form to Edit Outlet Profile
            _buildOutletForm(),
            const SizedBox(height: 24),

            // Logout Button
            _buildLogoutButton(context, userProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorCard(UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(userProvider.avatarUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userProvider.userName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  userProvider.email,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    userProvider.membership, // Displays "Vendor"
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutletForm() {
    return Form(
      key: _formKey,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.premiumShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengaturan Outlet Toko',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textDark),
            ),
            const SizedBox(height: 16),

            // Outlet Name
            const Text('Nama Outlet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textLight)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              validator: (val) => val == null || val.trim().isEmpty ? 'Nama outlet tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),

            // Open Hours
            const Text('Jam Operasional', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textLight)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _hoursController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                hintText: 'e.g. 08:00 - 20:00',
              ),
              validator: (val) => val == null || val.trim().isEmpty ? 'Jam operasional tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),

            // Outlet Address
            const Text('Alamat Toko', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textLight)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(12),
              ),
              validator: (val) => val == null || val.trim().isEmpty ? 'Alamat outlet tidak boleh kosong' : null,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, UserProvider userProvider) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () {
          userProvider.logout();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        icon: const Icon(Icons.logout, color: Colors.redAccent),
        label: const Text("Keluar Akun", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
