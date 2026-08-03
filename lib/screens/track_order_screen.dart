import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../providers/laundry_provider.dart';

class TrackOrderScreen extends StatelessWidget {
  final bool isFromNav;
  const TrackOrderScreen({super.key, this.isFromNav = false});

  @override
  Widget build(BuildContext context) {
    final laundryProvider = Provider.of<LaundryProvider>(context);
    final activeOrder = laundryProvider.activeOrder;

    // Fallback if order completes while on screen or if navigated directly with no order
    if (activeOrder == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Lacak Pesanan")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, color: AppTheme.textSuccess, size: 80),
              const SizedBox(height: 16),
              const Text("Pesanan Selesai!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              const Text("Pakaian Anda telah berhasil diantarkan.", style: TextStyle(color: AppTheme.textLight)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (isFromNav) {
                    // Stay on screen or reset tab? Usually, we just refresh state.
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: const Text("Kembali ke Beranda"),
              )
            ],
          ),
        ),
      );
    }

    // Determine progress state
    int currentStepIndex = 0; // Pickup
    if (activeOrder.status == 'Process') {
      currentStepIndex = 1;
    } else if (activeOrder.status == 'Delivery') {
      currentStepIndex = 2;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Lacak Pesanan"),
        leading: isFromNav
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            
            // Progress tracker header
            _buildProgressTracker(context, currentStepIndex),
            const SizedBox(height: 24),
            
            // Map
            Text("Peta Lokasi Kurir", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildInteractiveMap(context, currentStepIndex),
            const SizedBox(height: 24),
            
            // Items Detail
            Text("Detail Cucian", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildItemsList(activeOrder),
            const SizedBox(height: 24),
            
            // Bottom Action buttons (Chat support and Invoice)
            _buildActionButtons(context, activeOrder),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTracker(BuildContext context, int stepIndex) {
    final steps = [
      {"label": "Jemput", "desc": "Kurir menuju rumah Anda", "icon": Icons.directions_bike},
      {"label": "Proses Cuci", "desc": "Pakaian sedang dicuci", "icon": Icons.local_laundry_service},
      {"label": "Pengantaran", "desc": "Pakaian dikirim kembali", "icon": Icons.local_shipping},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.premiumShadow,
        border: Border.all(color: Colors.grey.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("STATUS PENGERJAAN", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  steps[stepIndex]["label"] as String,
                  style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              )
            ],
          ),
          const SizedBox(height: 4),
          Text(steps[stepIndex]["desc"] as String, style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold, fontSize: 14)),
          
          const SizedBox(height: 24),
          
          // Row layout representing the progress steps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (index) {
              bool isPassed = index <= stepIndex;
              bool isActive = index == stepIndex;
              
              return Expanded(
                child: Row(
                  children: [
                    // Step Dot/Icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isPassed ? AppTheme.primary : Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle,
                        boxShadow: isActive ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 8, spreadRadius: 1)] : null,
                      ),
                      child: Icon(
                        steps[index]["icon"] as IconData,
                        color: isPassed ? Colors.white : AppTheme.textLight,
                        size: 18,
                      ),
                    ),
                    // Line connector
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: index < stepIndex ? AppTheme.primary : Colors.grey.withOpacity(0.1),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveMap(BuildContext context, int stepIndex) {
    double riderProgress = 0.2;
    if (stepIndex == 1) riderProgress = 0.5;
    if (stepIndex == 2) riderProgress = 0.8;

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.lightBlue[50]!.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.08)),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Stack(
        children: [
          // Real map via flutter_map
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: const LatLng(-6.2088, 106.8456),
                  initialZoom: 13.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all, // Allow panning/zooming on the tracking screen
                  ),
                  onTap: (_, point) async {
                    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${point.latitude},${point.longitude}');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.loundry_modern',
                  ),
                ],
              ),
            ),
          ),
          
          // Courier Scooter
          AnimatedPositioned(
            duration: const Duration(seconds: 1),
            left: (riderProgress * 260) + 20,
            top: 100 - (riderProgress * 40),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.directions_bike, color: Colors.white, size: 18),
            ),
          ),
          
          // User Destination marker
          Positioned(
            right: 20,
            bottom: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: AppTheme.premiumShadow,
              ),
              child: const Row(
                children: [
                  Icon(Icons.home, color: Colors.green, size: 16),
                  SizedBox(width: 4),
                  Text("Rumah Anda", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                ],
              ),
            ),
          ),
          
          // Hub Marker
          Positioned(
            left: 20,
            top: 120,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: AppTheme.premiumShadow,
              ),
              child: const Row(
                children: [
                  Icon(Icons.store, color: Colors.orange, size: 16),
                  SizedBox(width: 4),
                  Text("CleanCloud Hub", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(LaundryOrder activeOrder) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeOrder.serviceName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Estimasi berat: ${activeOrder.estimatedWeight.toInt()} kg",
                      style: const TextStyle(color: AppTheme.textLight, fontSize: 11),
                    ),
                  ],
                ),
                Text(
                  "Rp${(activeOrder.totalPrice - 5000).toInt()}", // Subtracting delivery for breakdown
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Biaya Antar-Jemput",
                  style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                ),
                const Text(
                  "Rp5.000",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Pembayaran",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark),
                ),
                Text(
                  "Rp${activeOrder.totalPrice.toInt()}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, LaundryOrder activeOrder) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _showChatDialog(context),
              icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primary),
              label: const Text("Chat Support", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _showInvoiceDialog(context, activeOrder),
              icon: const Icon(Icons.receipt_long, color: Colors.white),
              label: const Text("Invoice", style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            height: 400,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppTheme.primary,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Kurir CleanCloud", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("Online", style: TextStyle(color: Colors.green, fontSize: 11)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildChatMessage("Halo Aditya, saya kurir penjemputan CleanCloud.", false),
                      _buildChatMessage("Saya sedang berkendara menuju lokasi Anda. Mohon siapkan laundry-nya ya.", false),
                      _buildChatMessage("Halo! Tentu saja, pakaian kotor sudah saya rapikan di kantung laundry.", true),
                      _buildChatMessage("Siap, estimasi tiba dalam 5-10 menit lagi.", false),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Ketik pesan...",
                          filled: true,
                          fillColor: Colors.grey.withOpacity(0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send, color: AppTheme.primary),
                      onPressed: () {},
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatMessage(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primary : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? Colors.white : AppTheme.textDark,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _showInvoiceDialog(BuildContext context, LaundryOrder activeOrder) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("INVOICE NOTA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                const Text("CleanCloud Laundry Services", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const Text("Kebayoran Baru Hub, Jakarta Selatan", style: TextStyle(color: AppTheme.textLight, fontSize: 11)),
                const SizedBox(height: 16),
                _buildInvoiceRow("Order ID", activeOrder.id),
                _buildInvoiceRow("Tanggal Pemesanan", activeOrder.date),
                _buildInvoiceRow("Layanan", activeOrder.serviceName),
                _buildInvoiceRow("Kecepatan", activeOrder.speed.name.toUpperCase()),
                _buildInvoiceRow("Metode Pembayaran", activeOrder.paymentMethod),
                const Divider(height: 30),
                const Text("Rincian Biaya:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                _buildInvoiceRow("Estimasi Cucian", "Rp${(activeOrder.totalPrice - activeOrder.estimatedWeight * 1000 - 5000).toInt()}"), // Simple breakdown
                _buildInvoiceRow("Biaya Pengiriman", "Rp5.000"),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TOTAL NOTA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      "Rp${activeOrder.totalPrice.toInt()}",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Unduh Invoice PDF"),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInvoiceRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textLight, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textDark)),
        ],
      ),
    );
  }
}


