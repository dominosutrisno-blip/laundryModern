import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/laundry_provider.dart';
import '../providers/vendor_provider.dart';
import 'main_navigation.dart';
import 'vendor/vendor_main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _signUpEmailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSignUpTab = false;
  String _selectedRole = 'customer';

  @override
  void dispose() {
    _emailController.dispose();
    _signUpEmailPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final laundryProvider = Provider.of<LaundryProvider>(context, listen: false);
      final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
      
      bool success = false;
      if (_isSignUpTab) {
        success = await userProvider.signUp(
          name: _emailController.text,
          emailOrPhone: _signUpEmailPhoneController.text,
          password: _passwordController.text,
          role: _selectedRole,
        );
      } else {
        success = await userProvider.login(
          _emailController.text,
          _passwordController.text,
        );
      }

      if (success) {
        if (userProvider.userId != null) {
          if (userProvider.role == 'vendor') {
            await vendorProvider.refreshVendorData(userProvider.userId!);
          } else {
            await laundryProvider.refreshDataForUser(userProvider.userId!);
          }
        }
        if (mounted) {
          final Widget nextNav = userProvider.role == 'vendor'
              ? const VendorMainNavigation()
              : const MainNavigation();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => nextNav),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isSignUpTab
                    ? "Pendaftaran gagal. Email/Nomor HP mungkin sudah terdaftar."
                    : "Email atau kata sandi tidak valid. Coba minimal 4 karakter.",
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    // Set default mock text for easier testing
    if (_emailController.text.isEmpty) {
      _emailController.text = "aditya.pratama@email.com";
      _passwordController.text = "password123";
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),

                // Logo Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud,
                    color: AppTheme.primary,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 12),

                // Brand name
                Text(
                  "Laundryku",
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  "Bersih Cepat & Hemat",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 40),

                // Custom Tab Toggle (Login vs Daftar)
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isSignUpTab = false),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !_isSignUpTab
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: !_isSignUpTab
                                  ? AppTheme.premiumShadow
                                  : null,
                            ),
                            child: Text(
                              "Login",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: !_isSignUpTab
                                    ? AppTheme.primary
                                    : AppTheme.textLight,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isSignUpTab = true),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _isSignUpTab
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _isSignUpTab
                                  ? AppTheme.premiumShadow
                                  : null,
                            ),
                            child: Text(
                              "Daftar Akun Baru",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _isSignUpTab
                                    ? AppTheme.primary
                                    : AppTheme.textLight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Form Inputs
                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isSignUpTab
                              ? "Nama Lengkap"
                              : "Phone Number or Email",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            hintText: _isSignUpTab
                                ? "e.g. Aditya Pratama"
                                : "e.g. +62 812 3456 or name@email.com",
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.05),
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              size: 20,
                              color: AppTheme.textLight,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Input ini tidak boleh kosong";
                            }
                            return null;
                          },
                        ),
                        if (_isSignUpTab) ...[
                          const SizedBox(height: 16),
                          const Text(
                            "Phone Number or Email",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _signUpEmailPhoneController,
                            decoration: InputDecoration(
                              hintText: "e.g. +62 812 3456 or name@email.com",
                              filled: true,
                              fillColor: Colors.grey.withOpacity(0.05),
                              prefixIcon: const Icon(
                                Icons.mail_outline,
                                size: 20,
                                color: AppTheme.textLight,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                            validator: (value) {
                              if (_isSignUpTab && (value == null || value.trim().isEmpty)) {
                                return "Input ini tidak boleh kosong";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Daftar Sebagai",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedRole,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey.withOpacity(0.05),
                              prefixIcon: const Icon(
                                Icons.badge_outlined,
                                size: 20,
                                color: AppTheme.textLight,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'customer',
                                child: Text('Pelanggan (Customer)'),
                              ),
                              DropdownMenuItem(
                                value: 'vendor',
                                child: Text('Pemilik Laundry (Vendor)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedRole = val;
                                });
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        const Text(
                          "Kata Sandi",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: "Masukkan kata sandi minimal 4 karakter",
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.05),
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 20,
                              color: AppTheme.textLight,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                                color: AppTheme.textLight,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Kata sandi tidak boleh kosong";
                            }
                            if (value.length < 4) {
                              return "Kata sandi terlalu pendek";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 10),

                        // Remember Me / Forgot Password
                        if (!_isSignUpTab)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: userProvider.rememberMe,
                                      onChanged: (val) {
                                        if (val != null) {
                                          userProvider.setRememberMe(val);
                                        }
                                      },
                                      activeColor: AppTheme.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Ingat saya",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textLight,
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text(
                                  "Lupa password?",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_isSignUpTab ? "Daftar Akun Baru" : "Login"),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Social Auth Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: Colors.grey.withOpacity(0.2)),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Atau lanjutkan dengan",
                        style: TextStyle(
                          color: AppTheme.textLight,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Colors.grey.withOpacity(0.2)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Google & WhatsApp buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final userProvider = Provider.of<UserProvider>(context, listen: false);
                          final laundryProvider = Provider.of<LaundryProvider>(context, listen: false);
                          final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
                          // Mock social login
                          await userProvider.login("GoogleUser", "12345");
                          if (userProvider.userId != null) {
                            if (userProvider.role == 'vendor') {
                              await vendorProvider.refreshVendorData(userProvider.userId!);
                            } else {
                              await laundryProvider.refreshDataForUser(userProvider.userId!);
                            }
                          }
                          if (context.mounted) {
                            final nextNav = userProvider.role == 'vendor'
                                ? const VendorMainNavigation()
                                : const MainNavigation();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => nextNav,
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.g_mobiledata_rounded,
                          color: Colors.red,
                          size: 30,
                        ),
                        label: const Text(
                          "Google",
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final userProvider = Provider.of<UserProvider>(context, listen: false);
                          final laundryProvider = Provider.of<LaundryProvider>(context, listen: false);
                          final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
                          // Mock social login
                          await userProvider.login("WhatsAppUser", "12345");
                          if (userProvider.userId != null) {
                            if (userProvider.role == 'vendor') {
                              await vendorProvider.refreshVendorData(userProvider.userId!);
                            } else {
                              await laundryProvider.refreshDataForUser(userProvider.userId!);
                            }
                          }
                          if (context.mounted) {
                            final nextNav = userProvider.role == 'vendor'
                                ? const VendorMainNavigation()
                                : const MainNavigation();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => nextNav,
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: Color.fromARGB(255, 52, 147, 52),
                          size: 20,
                        ),
                        label: const Text(
                          "WhatsApp",
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Terms and Conditions text
                const Text(
                  "Dengan melanjutkan, Anda menyetujui Ketentuan Layanan dan Kebijakan Privasi CleanCloud.",
                  style: TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 11,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
