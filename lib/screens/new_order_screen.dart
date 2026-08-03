import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/laundry_provider.dart';
import 'checkout_screen.dart';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final List<String> _dates = ["Hari Ini", "Besok", "Lusa"];
  final List<String> _times = ["09:00 - 11:00", "13:00 - 15:00", "16:00 - 18:00"];
  
  int _selectedDateIndex = 1; // Tomorrow by default
  int _selectedTimeIndex = 0; // Morning by default

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final laundryProvider = Provider.of<LaundryProvider>(context);
    final selectedService = laundryProvider.selectedService ?? laundryProvider.services[0];

    if (userProvider.role == 'vendor') {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Akses Ditolak"),
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.textDark,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.gpp_bad, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  "Vendor Tidak Dapat Membuat Pesanan",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  "Hanya Pelanggan (Customer) yang dapat membuat pesanan laundry baru.",
                  style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Pemesanan Baru"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  
                  // Section: Service Type Display
                  _buildServiceBadge(selectedService),
                  const SizedBox(height: 20),
                  
                  // Section: Pickup Details
                  Text(
                    "Pickup Details",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _buildAddressCard(context, userProvider),
                  const SizedBox(height: 24),
                  
                  // Section: Pickup Time Schedule
                  Text(
                    "Jadwal Penjemputan",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildSchedulePickers(),
                  const SizedBox(height: 24),
                  
                  // Section: Service Speed
                  Text(
                    "Kecepatan Layanan",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildSpeedSelector(laundryProvider),
                  const SizedBox(height: 24),
                  
                  // Section: Estimated Weight
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedService.id == 'kiloan' ? "Estimasi Berat (kg)" : "Estimasi Jumlah (pcs)",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${laundryProvider.estimatedWeight.toInt()} ${selectedService.id == 'kiloan' ? 'kg' : 'pcs'}",
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildWeightSlider(laundryProvider),
                  const SizedBox(height: 24),
                  
                  // Section: Order Summary
                  Text(
                    "Ringkasan Biaya",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildOrderSummary(laundryProvider, selectedService),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          
          // Action Button Area
          _buildBottomBar(context, laundryProvider, userProvider),
        ],
      ),
    );
  }

  Widget _buildServiceBadge(LaundryService service) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(service.icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Layanan Terpilih: ${service.name}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                service.description,
                style: const TextStyle(color: AppTheme.textLight, fontSize: 11),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, UserProvider userProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.premiumShadow,
        border: Border.all(color: Colors.grey.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          // Visual Map Header
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Real map via flutter_map
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: const LatLng(-6.2088, 106.8456),
                        initialZoom: 14.0,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none,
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
                // Map Pin
                const Icon(Icons.location_on, color: Colors.red, size: 36),
              ],
            ),
          ),
          
          // Address Info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          userProvider.currentAddress.label == "Kantor" ? Icons.work : Icons.home,
                          color: AppTheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          userProvider.currentAddress.label,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    
                    // Address Switcher dropdown/popup
                    PopupMenuButton<int>(
                      child: const Row(
                        children: [
                          Text("Ganti Alamat", style: TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                          Icon(Icons.arrow_drop_down, color: AppTheme.primary, size: 18),
                        ],
                      ),
                      onSelected: (int index) {
                        userProvider.selectAddress(index);
                      },
                      itemBuilder: (context) => List.generate(
                        userProvider.addresses.length,
                        (index) => PopupMenuItem(
                          value: index,
                          child: Text(userProvider.addresses[index].label),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  userProvider.currentAddress.fullAddress,
                  style: const TextStyle(color: AppTheme.textLight, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedulePickers() {
    return Column(
      children: [
        // Day selector
        Row(
          children: List.generate(
            _dates.length,
            (index) => Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDateIndex = index;
                  });
                },
                child: Container(
                  height: 48,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : 6,
                    right: index == _dates.length - 1 ? 0 : 6,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _selectedDateIndex == index ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedDateIndex == index ? AppTheme.primary : Colors.grey.withOpacity(0.15),
                    ),
                  ),
                  child: Text(
                    _dates[index],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _selectedDateIndex == index ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Time slot selector
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedTimeIndex,
              isExpanded: true,
              icon: const Icon(Icons.access_time, color: AppTheme.primary),
              onChanged: (int? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedTimeIndex = newValue;
                  });
                }
              },
              items: List.generate(
                _times.length,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text(_times[index], style: const TextStyle(fontSize: 14)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeedSelector(LaundryProvider provider) {
    final speeds = [
      {
        "speed": ServiceSpeed.reguler,
        "title": "Reguler",
        "duration": "3 Hari",
        "price": "+Rp4.000",
      },
      {
        "speed": ServiceSpeed.kilat,
        "title": "Kilat",
        "duration": "1 Hari",
        "price": "+Rp8.000",
      },
      {
        "speed": ServiceSpeed.express,
        "title": "Express",
        "duration": "6 Jam",
        "price": "+Rp12.000",
      },
    ];

    return Row(
      children: speeds.map((item) {
        bool isSelected = provider.selectedSpeed == item["speed"];
        return Expanded(
          child: GestureDetector(
            onTap: () => provider.updateSpeed(item["speed"] as ServiceSpeed),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              margin: EdgeInsets.only(
                left: item["speed"] == ServiceSpeed.reguler ? 0 : 4,
                right: item["speed"] == ServiceSpeed.express ? 0 : 4,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.accent : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.15),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    item["title"] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isSelected ? AppTheme.primaryDark : AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item["duration"] as String,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item["price"] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? AppTheme.primary : AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeightSlider(LaundryProvider provider) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: AppTheme.primary,
        inactiveTrackColor: Colors.grey.withOpacity(0.15),
        thumbColor: AppTheme.primary,
        overlayColor: AppTheme.primary.withOpacity(0.1),
        valueIndicatorColor: AppTheme.primary,
        valueIndicatorTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      child: Slider(
        value: provider.estimatedWeight,
        min: 1.0,
        max: 15.0,
        divisions: 14,
        label: "${provider.estimatedWeight.toInt()}",
        onChanged: (value) => provider.updateWeight(value),
      ),
    );
  }

  Widget _buildOrderSummary(LaundryProvider provider, LaundryService service) {
    final baseCost = provider.baseServiceCost;
    final speedCost = provider.serviceSpeedCost;
    final delivery = provider.deliveryFee;
    final total = provider.totalOrderCost;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            "Biaya Cucian (${provider.estimatedWeight.toInt()} ${service.id == 'kiloan' ? 'kg' : 'pcs'} x Rp${service.basePrice.toInt()})",
            "Rp${baseCost.toInt()}",
          ),
          const SizedBox(height: 10),
          _buildSummaryRow(
            "Biaya Kecepatan (${provider.selectedSpeed.name.toUpperCase()})",
            "Rp${speedCost.toInt()}",
          ),
          const SizedBox(height: 10),
          _buildSummaryRow("Biaya Pengantaran", "Rp${delivery.toInt()}"),
          const Divider(height: 24),
          _buildSummaryRow(
            "Total Estimasi",
            "Rp${total.toInt()}",
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isTotal ? AppTheme.textDark : AppTheme.textLight,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? AppTheme.primary : AppTheme.textDark,
            fontSize: isTotal ? 16 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, LaundryProvider laundryProvider, UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Estimasi Total", style: TextStyle(color: AppTheme.textLight, fontSize: 11)),
                const SizedBox(height: 4),
                Text(
                  "Rp${laundryProvider.totalOrderCost.toInt()}",
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    // Update the schedule details inside the provider
                    laundryProvider.updateSchedule(
                      _dates[_selectedDateIndex],
                      _times[_selectedTimeIndex],
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Place Order"),
                      SizedBox(width: 8),
                      Icon(Icons.payment, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


