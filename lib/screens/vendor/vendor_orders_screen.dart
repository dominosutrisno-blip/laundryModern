import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/vendor_provider.dart';
import '../../theme/app_theme.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({super.key});

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vendorProvider = Provider.of<VendorProvider>(context);
    final orders = vendorProvider.orders;

    // Filter orders
    final pendingOrders = orders.where((o) => o['status']?.toString().toLowerCase() == 'pending').toList();
    final activeOrders = orders.where((o) {
      final status = o['status']?.toString().toLowerCase() ?? '';
      return status == 'picked up' || status == 'washing' || status == 'ready';
    }).toList();
    final completedOrders = orders.where((o) {
      final status = o['status']?.toString().toLowerCase() ?? '';
      return status == 'completed' || status == 'delivered' || status == 'rejected';
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Pesanan'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textDark,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textLight,
          indicatorColor: AppTheme.primary,
          tabs: [
            Tab(text: 'Baru (${pendingOrders.length})'),
            Tab(text: 'Proses (${activeOrders.length})'),
            Tab(text: 'Selesai (${completedOrders.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList(pendingOrders, isPendingTab: true),
          _buildOrderList(activeOrders, isActiveTab: true),
          _buildOrderList(completedOrders),
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Map<String, dynamic>> orders, {bool isPendingTab = false, bool isActiveTab = false}) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Tidak ada pesanan di kategori ini',
              style: TextStyle(color: Colors.grey[600], fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order, isPendingTab: isPendingTab, isActiveTab: isActiveTab);
      },
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order, {required bool isPendingTab, required bool isActiveTab}) {
    final orderId = order['id'] ?? 'FCC-xxxxx';
    final service = order['serviceName'] ?? 'Laundry';
    final date = order['date'] ?? '';
    final total = order['totalPrice'] ?? 0.0;
    final address = order['address'] ?? '';
    final pickupTime = order['pickupTime'] ?? '';
    final status = order['status'] ?? 'Pending';

    Color statusColor = Colors.orange;
    if (status == 'Completed' || status == 'Delivered') statusColor = Colors.green;
    if (status == 'Washing' || status == 'Picked Up' || status == 'Ready') statusColor = AppTheme.primary;
    if (status == 'Rejected') statusColor = Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID & Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  orderId,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Service & Total Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  service,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'Rp ${total.toInt()}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pickup Info
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: AppTheme.textLight),
                const SizedBox(width: 6),
                Text(
                  '$date ($pickupTime)',
                  style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Address Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textLight),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    address,
                    style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                  ),
                ),
              ],
            ),

            if (isPendingTab || isActiveTab) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
            ],

            // Action Buttons
            if (isPendingTab)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _handleReject(orderId),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Tolak'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => _handleAccept(orderId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Terima'),
                  ),
                ],
              ),

            if (isActiveTab)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Update Status Pengerjaan:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                  ),
                  DropdownButton<String>(
                    value: status,
                    items: const [
                      DropdownMenuItem(value: 'Picked Up', child: Text('Picked Up')),
                      DropdownMenuItem(value: 'Washing', child: Text('Washing')),
                      DropdownMenuItem(value: 'Ready', child: Text('Ready')),
                      DropdownMenuItem(value: 'Delivered', child: Text('Delivered / Selesai')),
                    ],
                    onChanged: (newVal) {
                      if (newVal != null) {
                        _handleUpdateStatus(orderId, newVal);
                      }
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _handleAccept(String orderId) async {
    final provider = Provider.of<VendorProvider>(context, listen: false);
    final success = await provider.acceptOrder(orderId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Pesanan diterima!' : 'Gagal memproses pesanan.'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _handleReject(String orderId) async {
    final provider = Provider.of<VendorProvider>(context, listen: false);
    final success = await provider.rejectOrder(orderId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Pesanan ditolak!' : 'Gagal menolak pesanan.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleUpdateStatus(String orderId, String newStatus) async {
    final provider = Provider.of<VendorProvider>(context, listen: false);
    // If set to Delivered, status in DB could be 'Delivered' or 'Completed'
    final dbStatus = newStatus == 'Delivered' ? 'Completed' : newStatus;
    final success = await provider.updateStatus(orderId, dbStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Status pengerjaan diperbarui!' : 'Gagal memperbarui status.'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
