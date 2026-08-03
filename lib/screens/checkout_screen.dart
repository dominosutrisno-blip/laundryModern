import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/laundry_provider.dart';
import 'track_order_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final List<Map<String, dynamic>> _paymentMethods = [
    {
      "category": "INSTANT PAYMENT",
      "methods": [
        {"id": "QRIS", "name": "QRIS", "sub": "Pay with any banking or e-wallet app", "icon": Icons.qr_code_scanner},
      ]
    },
    {
      "category": "E-WALLET",
      "methods": [
        {"id": "GoPay", "name": "GoPay", "sub": "", "icon": Icons.account_balance_wallet_outlined},
        {"id": "OVO", "name": "OVO", "sub": "", "icon": Icons.wallet_outlined},
        {"id": "ShopeePay", "name": "ShopeePay", "sub": "", "icon": Icons.payment_outlined},
      ]
    },
    {
      "category": "BANK TRANSFER (VA)",
      "methods": [
        {"id": "BCA VA", "name": "BCA Virtual Account", "sub": "", "icon": Icons.account_balance},
        {"id": "Mandiri VA", "name": "Mandiri Virtual Account", "sub": "", "icon": Icons.account_balance},
      ]
    },
    {
      "category": "OTHERS",
      "methods": [
        {"id": "COD", "name": "Bayar di Tempat (COD)", "sub": "Pay in cash when driver arrives", "icon": Icons.monetization_on_outlined},
      ]
    }
  ];

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final laundryProvider = Provider.of<LaundryProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Metode Pembayaran"),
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
                  
                  // Billing Total Header Card
                  _buildTotalCard(laundryProvider.totalOrderCost),
                  const SizedBox(height: 24),
                  
                  Text(
                    "PILIH METODE PEMBAYARAN",
                    style: TextStyle(
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Grouped Payment Lists
                  ..._paymentMethods.map((group) => _buildPaymentGroup(group, laundryProvider)).toList(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Payment Action Bar
          _buildPaymentActionBar(laundryProvider, userProvider),
        ],
      ),
    );
  }

  Widget _buildTotalCard(double total) {
    return Container(
      width: double.infinity,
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
          const Text(
            "Total Tagihan",
            style: TextStyle(color: AppTheme.textLight, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            "Rp${total.toInt()}",
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Divider(height: 24),
          const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.textLight, size: 14),
              SizedBox(width: 8),
              Text(
                "Sudah termasuk biaya jemput & antar laundry.",
                style: TextStyle(color: AppTheme.textLight, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentGroup(Map<String, dynamic> group, LaundryProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12.0, bottom: 8.0, left: 4.0),
          child: Text(
            group["category"] as String,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppTheme.textLight,
            ),
          ),
        ),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.withOpacity(0.08)),
          ),
          child: Column(
            children: (group["methods"] as List<Map<String, dynamic>>).map((method) {
              bool isSelected = provider.selectedPaymentMethod == method["id"];
              return Column(
                children: [
                  ListTile(
                    onTap: () => provider.selectPaymentMethod(method["id"] as String),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        method["icon"] as IconData,
                        color: isSelected ? AppTheme.primary : AppTheme.textLight,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      method["name"] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isSelected ? AppTheme.primaryDark : AppTheme.textDark,
                      ),
                    ),
                    subtitle: (method["sub"] as String).isNotEmpty
                        ? Text(method["sub"] as String, style: const TextStyle(fontSize: 11))
                        : null,
                    trailing: Radio<String>(
                      value: method["id"] as String,
                      groupValue: provider.selectedPaymentMethod,
                      activeColor: AppTheme.primary,
                      onChanged: (val) {
                        if (val != null) provider.selectPaymentMethod(val);
                      },
                    ),
                  ),
                  if (method != (group["methods"] as List).last)
                    Divider(height: 1, indent: 60, color: Colors.grey.withOpacity(0.08)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentActionBar(LaundryProvider laundryProvider, UserProvider userProvider) {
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
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              if (laundryProvider.selectedPaymentMethod == "QRIS") {
                _showQRISModal(context, laundryProvider, userProvider);
              } else {
                _finalizeOrder(laundryProvider, userProvider);
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Bayar Sekarang (via ${laundryProvider.selectedPaymentMethod})"),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _finalizeOrder(LaundryProvider laundryProvider, UserProvider userProvider) {
    // Place order via provider
    laundryProvider.placeOrder(userProvider.currentAddress.fullAddress);
    
    // SnackBar notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text("Pesanan berhasil dipesan dengan metode ${laundryProvider.selectedPaymentMethod}!")),
          ],
        ),
        backgroundColor: AppTheme.textSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Navigate to Track Order Screen, replacing checkout screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const TrackOrderScreen()),
      (route) => route.isFirst, // Back goes to MainNavigation (Home/Tabs)
    );
  }

  void _showQRISModal(BuildContext context, LaundryProvider laundryProvider, UserProvider userProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Pembayaran QRIS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  "Pindai kode QRIS di bawah ini untuk menyelesaikan pembayaran pesanan CleanCloud Anda.",
                  style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                
                // Vector drawn QR Code simulator
                Container(
                  width: 180,
                  height: 180,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.withOpacity(0.2), width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CustomPaint(
                    painter: QRISPainter(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Total: Rp${laundryProvider.totalOrderCost.toInt()}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      _finalizeOrder(laundryProvider, userProvider);
                    },
                    child: const Text("Saya Sudah Membayar"),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

// Vector QR Code Painter
class QRISPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    // Draw QR anchors (outer square boxes)
    _drawAnchor(canvas, const Offset(15, 15), 35, fillPaint);
    _drawAnchor(canvas, Offset(size.width - 50, 15), 35, fillPaint);
    _drawAnchor(canvas, Offset(15, size.height - 50), 35, fillPaint);

    // Random QR mock blocks
    canvas.drawRect(Rect.fromLTWH(65, 15, 20, 10), fillPaint);
    canvas.drawRect(Rect.fromLTWH(95, 25, 10, 30), fillPaint);
    canvas.drawRect(Rect.fromLTWH(15, 65, 30, 20), fillPaint);
    canvas.drawRect(Rect.fromLTWH(60, 60, 40, 40), fillPaint);
    canvas.drawRect(Rect.fromLTWH(115, 65, 15, 15), fillPaint);
    
    canvas.drawRect(Rect.fromLTWH(size.width - 50, 65, 20, 20), fillPaint);
    canvas.drawRect(Rect.fromLTWH(65, 115, 30, 30), fillPaint);
    canvas.drawRect(Rect.fromLTWH(115, 110, 35, 10), fillPaint);
    canvas.drawRect(Rect.fromLTWH(15, 115, 20, 15), fillPaint);

    // Central clean dot logo
    final logoBg = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 18, logoBg);
    final logoCenter = Paint()..color = AppTheme.primary;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 12, logoCenter);
  }

  void _drawAnchor(Canvas canvas, Offset offset, double size, Paint paint) {
    // Outer border
    canvas.drawRect(Rect.fromLTWH(offset.dx, offset.dy, size, size), paint);
    // Inner white gap
    final whitePaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(offset.dx + 5, offset.dy + 5, size - 10, size - 10), whitePaint);
    // Inner solid core
    canvas.drawRect(Rect.fromLTWH(offset.dx + 10, offset.dy + 10, size - 20, size - 20), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
