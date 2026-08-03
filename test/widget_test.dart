import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cleancloud/main.dart';
import 'package:cleancloud/providers/user_provider.dart';
import 'package:cleancloud/providers/laundry_provider.dart';
import 'package:cleancloud/providers/vendor_provider.dart';

void main() {
  testWidgets('CleanCloud App smoke test - starts on Onboarding', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => LaundryProvider()),
          ChangeNotifierProvider(create: (_) => VendorProvider()),
        ],
        child: const CleanCloudApp(isLoggedIn: false, role: 'customer'),
      ),
    );

    // Verify that onboarding screen shows the brand name
    expect(find.text('CleanCloud'), findsOneWidget);
    
    // Verify that the initial button text exists (Lanjutkan)
    expect(find.text('Lanjutkan'), findsOneWidget);
  });
}
