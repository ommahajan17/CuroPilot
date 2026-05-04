import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../Controller/auth_controller.dart';
import '../utils/form_validators.dart';
import 'register_page_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  final controller = Get.put(AuthController());
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  final Color primaryBlue = const Color(0xFF2E6FF3);
  bool _obscurePassword = true;

  // ✅ Error tracking for real-time validation
  var emailError = "".obs;
  var passwordError = "".obs;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeIn));
    _slide = Tween(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    // ✅ Add real-time validation listeners
    emailController.addListener(_validateEmail);
    passwordController.addListener(_validatePassword);
  }

  // ✅ REAL-TIME VALIDATION METHODS
  void _validateEmail() {
    emailError.value =
        FormValidators.validateEmail(emailController.text) ?? "";
  }

  void _validatePassword() {
    if (passwordController.text.trim().isEmpty) {
      passwordError.value = "Password is required";
    } else {
      passwordError.value = "";
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            height: size.height * 0.45,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryBlue, const Color(0xFF1A45A0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.02),
                    Lottie.asset(
                      'assets/lotties/login.json',
                      height: size.height * 0.22,
                    ),
                    Text(
                      "CuroPilot",
                      style: TextStyle(
                        fontSize: size.width * 0.09,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "REAL-TIME EMERGENCY COORDINATION",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.08,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, -5),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              const SizedBox(height: 30),
                              Text(
                                "LOGIN",
                                style: TextStyle(
                                  fontSize: size.width * 0.065,
                                  fontWeight: FontWeight.w900,
                                  color: primaryBlue,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 25),
                              _emailFields(),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  _role("Paramedic", isLeft: true),
                                  _role("Driver", isLeft: false),
                                ],
                              ),
                              const SizedBox(height: 30),
                              Obx(
                                () => AnimatedScale(
                                  scale: controller.isLoading.value ? 0.95 : 1,
                                  duration: const Duration(milliseconds: 200),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 60,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryBlue,
                                        elevation: 5,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          controller.isLoading.value
                                              ? null
                                              : _handleLogin,
                                      child:
                                          controller.isLoading.value
                                              ? const CircularProgressIndicator(
                                                color: Colors.white,
                                              )
                                              : const Text(
                                                "LOGIN",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                  letterSpacing: 1.5,
                                                  fontSize: 16,
                                                ),
                                              ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextButton(
                                onPressed:
                                    () => Get.to(() => const RegisterView()),
                                child: Text(
                                  "New to CuroPilot? Register Here",
                                  style: TextStyle(
                                    color: primaryBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogin() {
    controller.isRegisteringFlow.value = false;

    // ✅ COMPREHENSIVE VALIDATION USING FORM VALIDATORS
    final errors = FormValidators.validateLogin(
      email: emailController.text,
      password: passwordController.text,
    );

    if (errors.isNotEmpty) {
      Get.snackbar(
        "Login Failed",
        errors.values.first,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    // ✅ All validations passed
    controller.loginWithEmail(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
  }

  Widget _emailFields() => Column(
    key: const ValueKey("email"),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label("Email Address"),
      Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.email, color: Colors.grey.shade600),
                hintText: "e.g. om@gmail.com",
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.bold,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: emailError.value.isEmpty ? primaryBlue : Colors.red,
                    width: 2.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: emailError.value.isEmpty
                        ? Colors.grey.shade300
                        : Colors.red.shade300,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            // ✅ Helper Text
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                FormValidators.getEmailHelper(),
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            // ✅ Error Message
            if (emailError.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        emailError.value,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      _label("Password"),
      Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.lock, color: Colors.grey.shade600),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey.shade600,
                  ),
                  onPressed:
                      () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                hintText: "Enter Password",
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.bold,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: passwordError.value.isEmpty ? primaryBlue : Colors.red,
                    width: 2.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: passwordError.value.isEmpty
                        ? Colors.grey.shade300
                        : Colors.red.shade300,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            // ✅ Helper Text
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                "Enter your password to access CuroPilot",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // ✅ Error Message
            if (passwordError.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        passwordError.value,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        color: primaryBlue,
        fontWeight: FontWeight.w900,
        fontSize: 13,
        letterSpacing: 0.5,
      ),
    ),
  );

  Widget _role(String role, {required bool isLeft}) => Expanded(
    child: Obx(() {
      bool isSelected =
          controller.selectedRole.value.toLowerCase() == role.toLowerCase();
      return GestureDetector(
        onTap: () => controller.selectedRole.value = role.toLowerCase(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? primaryBlue : Colors.white,
            border: Border.all(
              color: isSelected ? primaryBlue : Colors.grey.shade300,
              width: 2,
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isLeft ? 12 : 0),
              bottomLeft: Radius.circular(isLeft ? 12 : 0),
              topRight: Radius.circular(isLeft ? 0 : 12),
              bottomRight: Radius.circular(isLeft ? 0 : 12),
            ),
          ),
          child: Center(
            child: Text(
              role,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      );
    }),
  );
}
