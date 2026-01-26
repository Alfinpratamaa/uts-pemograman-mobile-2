import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../main.dart';
import 'register_page.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [RoyalTheme.darkNavy, RoyalTheme.darkBurgundy, RoyalTheme.burgundy],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Royal Crown Logo
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: RoyalTheme.gold, width: 3),
                      color: RoyalTheme.darkBurgundy.withValues(alpha: 0.5),
                      boxShadow: [
                        BoxShadow(color: RoyalTheme.gold.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 5),
                      ],
                    ),
                    child: Icon(Icons.castle, size: 60, color: RoyalTheme.gold),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'ShopKing',
                    style: GoogleFonts.cinzelDecorative(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: RoyalTheme.gold,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(2, 2)),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '⚜ Royal Marketplace ⚜',
                    style: GoogleFonts.cinzel(fontSize: 14, color: RoyalTheme.parchment),
                  ),
                  SizedBox(height: 40),

                  // Login Card with Royal Frame
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: RoyalTheme.gold, width: 2),
                      boxShadow: [
                        BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 5)),
                      ],
                    ),
                    child: Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_florist, color: RoyalTheme.gold, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Enter the Kingdom',
                                  style: GoogleFonts.cinzel(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: RoyalTheme.burgundy,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.local_florist, color: RoyalTheme.gold, size: 16),
                              ],
                            ),
                            SizedBox(height: 24),
                            TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.lora(),
                              decoration: InputDecoration(
                                labelText: 'Royal Email',
                                prefixIcon: Icon(Icons.mail_outline, color: RoyalTheme.burgundy),
                              ),
                            ),
                            SizedBox(height: 16),
                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              style: GoogleFonts.lora(),
                              decoration: InputDecoration(
                                labelText: 'Secret Key',
                                prefixIcon: Icon(Icons.vpn_key, color: RoyalTheme.burgundy),
                              ),
                            ),
                            SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Get.to(() => ForgotPasswordPage()),
                                child: Text(
                                  'Forgot your key?',
                                  style: GoogleFonts.lora(color: RoyalTheme.burgundy, fontSize: 12),
                                ),
                              ),
                            ),
                            SizedBox(height: 16),
                            Obx(() => SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: authController.isLoading.value
                                    ? null
                                    : () async {
                                        if (emailController.text.isEmpty ||
                                            passwordController.text.isEmpty) {
                                          Get.snackbar('Royal Notice', 'Please fill all fields');
                                          return;
                                        }
                                        final success = await authController.login(
                                          emailController.text,
                                          passwordController.text,
                                        );
                                        if (success) {
                                          Get.offAllNamed('/');
                                        }
                                      },
                                icon: authController.isLoading.value
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: RoyalTheme.gold, strokeWidth: 2),
                                      )
                                    : Icon(Icons.login),
                                label: Text(authController.isLoading.value ? 'Entering...' : 'Enter Kingdom'),
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  // Register Link
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("New to the realm? ", style: GoogleFonts.lora(color: RoyalTheme.parchment)),
                        GestureDetector(
                          onTap: () => Get.to(() => RegisterPage()),
                          child: Text(
                            'Join the Kingdom',
                            style: GoogleFonts.cinzel(
                              color: RoyalTheme.gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
