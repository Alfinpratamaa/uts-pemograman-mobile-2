import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../main.dart';

class RegisterPage extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  RegisterPage({super.key});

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
                  // Royal Shield Logo
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: RoyalTheme.gold, width: 3),
                      color: RoyalTheme.darkBurgundy.withValues(alpha: 0.5),
                      boxShadow: [
                        BoxShadow(color: RoyalTheme.gold.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 5),
                      ],
                    ),
                    child: Icon(Icons.shield, size: 50, color: RoyalTheme.gold),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Join the Kingdom',
                    style: GoogleFonts.cinzelDecorative(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: RoyalTheme.gold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '⚜ Register as Noble ⚜',
                    style: GoogleFonts.cinzel(fontSize: 14, color: RoyalTheme.parchment),
                  ),
                  SizedBox(height: 32),

                  // Register Card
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
                            TextField(
                              controller: nameController,
                              style: GoogleFonts.lora(),
                              decoration: InputDecoration(
                                labelText: 'Noble Name',
                                prefixIcon: Icon(Icons.badge, color: RoyalTheme.burgundy),
                              ),
                            ),
                            SizedBox(height: 16),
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
                            SizedBox(height: 16),
                            TextField(
                              controller: confirmPasswordController,
                              obscureText: true,
                              style: GoogleFonts.lora(),
                              decoration: InputDecoration(
                                labelText: 'Confirm Key',
                                prefixIcon: Icon(Icons.vpn_key_off, color: RoyalTheme.burgundy),
                              ),
                            ),
                            SizedBox(height: 24),
                            Obx(() => SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: authController.isLoading.value
                                    ? null
                                    : () async {
                                        if (nameController.text.isEmpty ||
                                            emailController.text.isEmpty ||
                                            passwordController.text.isEmpty) {
                                          Get.snackbar('Royal Notice', 'Please fill all fields');
                                          return;
                                        }
                                        if (passwordController.text != confirmPasswordController.text) {
                                          Get.snackbar('Royal Notice', 'Keys do not match');
                                          return;
                                        }
                                        final success = await authController.register(
                                          emailController.text,
                                          passwordController.text,
                                          nameController.text,
                                        );
                                        if (success) {
                                          Get.snackbar(
                                            'Welcome to the Kingdom!',
                                            'Check your email to verify your account',
                                            duration: Duration(seconds: 5),
                                          );
                                          Get.offAllNamed('/');
                                        }
                                      },
                                icon: authController.isLoading.value
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: RoyalTheme.gold, strokeWidth: 2),
                                      )
                                    : Icon(Icons.person_add),
                                label: Text(authController.isLoading.value ? 'Joining...' : 'Join Kingdom'),
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  // Login Link
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Already a noble? ", style: GoogleFonts.lora(color: RoyalTheme.parchment)),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Text(
                            'Enter Kingdom',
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
