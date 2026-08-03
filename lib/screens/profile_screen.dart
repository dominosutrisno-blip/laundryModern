import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Profil & Alamat"),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            
            // Profile Card (Avatar + Membership)
            _buildProfileCard(context, userProvider),
            const SizedBox(height: 24),
            
            // Details Card (Phone, Email)
            _buildContactDetails(context, userProvider),
            const SizedBox(height: 24),
            
            // Address Manager Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Alamat Saya", style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: () => _showAddAddressDialog(context, userProvider),
                  icon: const Icon(Icons.add, size: 16, color: AppTheme.primary),
                  label: const Text("Tambah", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildAddressManager(context, userProvider),
            const SizedBox(height: 24),
            
            // App Actions (Help Center, Logout)
            _buildActionButtons(context, userProvider),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserProvider userProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.premiumShadow,
        border: Border.all(color: Colors.grey.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 3),
              boxShadow: AppTheme.premiumShadow,
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundImage: NetworkImage(userProvider.avatarUrl),
              backgroundColor: Colors.grey.withOpacity(0.1),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userProvider.userName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.textDark),
          ),
          const SizedBox(height: 4),
          Text(
            "Member ${userProvider.membership} Sejac 2023",
            style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetails(BuildContext context, UserProvider userProvider) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildContactRow(Icons.phone_outlined, "Nomor Telepon", userProvider.phone),
            const Divider(height: 24, color: Colors.grey, thickness: 0.1),
            _buildContactRow(Icons.mail_outline, "Alamat Email", userProvider.email),
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primary, size: 18),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppTheme.textLight, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark)),
          ],
        )
      ],
    );
  }

  Widget _buildAddressManager(BuildContext context, UserProvider userProvider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: userProvider.addresses.length,
      itemBuilder: (context, index) {
        final address = userProvider.addresses[index];
        bool isSelected = userProvider.selectedAddressIndex == index;
        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.08),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected ? AppTheme.premiumShadow : null,
          ),
          child: ListTile(
            onTap: () => userProvider.selectAddress(index),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                address.label == "Kantor" ? Icons.work_outline : Icons.home_outlined,
                color: isSelected ? AppTheme.primary : AppTheme.textLight,
                size: 20,
              ),
            ),
            title: Row(
              children: [
                Text(
                  address.label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isSelected ? AppTheme.primaryDark : AppTheme.textDark,
                  ),
                ),
                if (address.isDefault) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.textSuccess.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "Utama",
                      style: TextStyle(color: AppTheme.textSuccess, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  )
                ]
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(address.fullAddress, style: const TextStyle(fontSize: 12, height: 1.3)),
            ),
            trailing: userProvider.addresses.length > 1
                ? IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                    onPressed: () {
                      if (isSelected) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Tidak bisa menghapus alamat aktif")),
                        );
                      } else {
                        userProvider.removeAddress(index);
                      }
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context, UserProvider userProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () => _showHelpCenter(context),
            icon: const Icon(Icons.help_center_outlined, color: Colors.white),
            label: const Text("Pusat Bantuan"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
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
        ),
      ],
    );
  }

  void _showAddAddressDialog(BuildContext context, UserProvider userProvider) {
    final labelController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Alamat Baru"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: "Label Alamat (misal: Rumah, Kost)",
                  hintText: "Rumah Ke-2",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Alamat Lengkap",
                  hintText: "Jl. Sudirman No. 45, Jakarta",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: AppTheme.textLight)),
            ),
            ElevatedButton(
              onPressed: () {
                if (labelController.text.trim().isNotEmpty && addressController.text.trim().isNotEmpty) {
                  userProvider.addAddress(labelController.text.trim(), addressController.text.trim());
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Alamat berhasil ditambahkan!")),
                  );
                }
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  void _showHelpCenter(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pusat Bantuan"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Butuh bantuan operasional CleanCloud? Hubungi customer service kami:", style: TextStyle(fontSize: 13, height: 1.4)),
              SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.phone, color: AppTheme.primary, size: 18),
                  SizedBox(width: 8),
                  Text("CS Hotline: 1500-CLOUD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.mail, color: AppTheme.primary, size: 18),
                  SizedBox(width: 8),
                  Text("Email: support@cleancloud.co.id", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Mengerti"),
            ),
          ],
        );
      },
    );
  }
}
