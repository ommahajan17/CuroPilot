import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../Controller/auth_controller.dart';
import '../utils/form_validators.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});
  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView>
    with SingleTickerProviderStateMixin {
  final controller = Get.find<AuthController>();

  final nameController = TextEditingController();
  final licenseController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var selectedGender = "".obs;

  // ✅ Error tracking for real-time validation
  var nameError = "".obs;
  var licenseError = "".obs;
  var phoneError = "".obs;
  var emailError = "".obs;
  var passwordError = "".obs;
  var passwordStrength = <String, dynamic>{
    'strength': 'None',
    'color': 0xFFCCCCCC,
    'percent': 0.0,
  }.obs;

  late AnimationController _anim;
  late Animation<Offset> _slide;
  final Color primaryBlue = const Color(0xFF2E6FF3);
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slide = Tween(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    // ✅ Add real-time validation listeners
    nameController.addListener(_validateName);
    licenseController.addListener(_validateLicense);
    phoneController.addListener(_validatePhone);
    emailController.addListener(_validateEmail);
    passwordController.addListener(_validatePassword);
  }

  // ✅ REAL-TIME VALIDATION METHODS
  void _validateName() {
    nameError.value =
        FormValidators.validateName(nameController.text) ?? "";
  }

  void _validateLicense() {
    licenseError.value =
        FormValidators.validateLicense(licenseController.text) ?? "";
  }

  void _validatePhone() {
    phoneError.value =
        FormValidators.validatePhoneNumber(phoneController.text) ?? "";
  }

  void _validateEmail() {
    emailError.value =
        FormValidators.validateEmail(emailController.text) ?? "";
  }

  void _validatePassword() {
    final error =
        FormValidators.validatePassword(passwordController.text);
    passwordError.value = error ?? "";
    
    // Update password strength indicator
    if (passwordController.text.isNotEmpty) {
      passwordStrength.value =
          FormValidators.getPasswordStrength(passwordController.text);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    nameController.dispose();
    licenseController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final blue = const Color(0xFF2E6FF3);

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Container(
            height: size.height * 0.45,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [blue, const Color(0xFF1A45A0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SlideTransition(
              position: _slide,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Lottie.asset(
                    'assets/lotties/ambulance.json',
                    height: size.height * 0.12,
                  ),
                  Text(
                    'join_curopilot'.tr,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'registration'.tr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 25),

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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 35),
                            Center(
                              child: Text(
                                'your_details'.tr,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: blue,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            _label('full_name'.tr),
                            _buildValidatedInput(
                              controller: nameController,
                              hint: "e.g. Om Mahajan",
                              icon: Icons.person,
                              errorRx: nameError,
                              helperText: FormValidators.getNameHelper(),
                            ),
                            const SizedBox(height: 20),

                            _label('biological_sex'.tr),
                            Obx(
                              () => DropdownButtonFormField<String>(
                                value:
                                    selectedGender.value.isEmpty
                                        ? null
                                        : selectedGender.value,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(Icons.wc, color: Colors.grey.shade600),
                                  hintText: 'select_gender'.tr,
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: primaryBlue, width: 2.5),
                                  ),
                                ),
                                items:
                                    [
                                          'Male',
                                          'Female',
                                          'Non-Binary / Other',
                                          'Prefer not to say',
                                        ]
                                        .map(
                                          (g) => DropdownMenuItem(
                                            value: g,
                                            child: Text(
                                              g,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (val) => selectedGender.value = val!,
                              ),
                            ),
                            const SizedBox(height: 20),

                            _label('medical_license'.tr),
                            _buildValidatedInput(
                              controller: licenseController,
                              hint: "e.g. ABC-12345",
                              icon: Icons.badge,
                              errorRx: licenseError,
                              helperText: FormValidators.getLicenseHelper(),
                            ),
                            const SizedBox(height: 20),

                            _label('assigned_hospital'.tr),
                            Obx(
                              () => DropdownButtonFormField<String>(
                                value:
                                    controller.selectedHospitalId.value.isEmpty
                                        ? null
                                        : controller.selectedHospitalId.value,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(Icons.local_hospital, color: Colors.grey.shade600),
                                  hintText: 'select_hospital'.tr,
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: primaryBlue, width: 2.5),
                                  ),
                                ),
                                items:
                                    controller.hospitals
                                        .map(
                                          (h) => DropdownMenuItem(
                                            value: h['id'] as String,
                                            child: Text(
                                              h['name'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged:
                                    (val) =>
                                        controller.selectedHospitalId.value =
                                            val!,
                              ),
                            ),
                            const SizedBox(height: 20),

                            _label('professional_role'.tr),
                            Row(
                              children: [
                                _roleButton("Paramedic", 'paramedic'.tr, true),
                                _roleButton("Driver", 'driver'.tr, false),
                              ],
                            ),
                            const SizedBox(height: 20),

                            _label('mobile_number'.tr),
                            _buildValidatedInput(
                              controller: phoneController,
                              hint: "e.g. 9876543210",
                              icon: Icons.phone,
                              errorRx: phoneError,
                              helperText: FormValidators.getPhoneHelper(),
                              inputType: TextInputType.phone,
                              maxLength: 10,
                            ),
                            const SizedBox(height: 20),

                            _label('email_address'.tr),
                            _buildValidatedInput(
                              controller: emailController,
                              hint: "e.g. om@gmail.com",
                              icon: Icons.email,
                              errorRx: emailError,
                              helperText: FormValidators.getEmailHelper(),
                              inputType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 20),

                            _label('create_password'.tr),
                            _buildPasswordInput(),
                            const SizedBox(height: 40),

                            Obx(
                              () => AnimatedScale(
                                scale: controller.isLoading.value ? 0.95 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: blue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 5,
                                    ),
                                    onPressed:
                                        controller.isLoading.value
                                            ? null
                                            : _handleRegister,
                                    child:
                                        controller.isLoading.value
                                            ? const CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                            : Text(
                                              'request_access'.tr,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            Center(
                              child: TextButton(
                                onPressed: () => Get.back(),
                                child: RichText(
                                  text: TextSpan(
                                    text: 'already_registered'.tr,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'login_here'.tr,
                                        style: TextStyle(
                                          color: primaryBlue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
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
        ],
      ),
    );
  }

  Widget _roleButton(String role, String label, bool isLeft) => Expanded(
    child: Obx(() {
      bool isSelected =
          controller.selectedRole.value.toLowerCase() == role.toLowerCase();
      return GestureDetector(
        onTap: () => controller.selectedRole.value = role.toLowerCase(),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isSelected ? primaryBlue : Colors.white,
            border: Border.all(color: primaryBlue),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isLeft ? 8 : 0),
              bottomLeft: Radius.circular(isLeft ? 8 : 0),
              topRight: Radius.circular(isLeft ? 0 : 8),
              bottomRight: Radius.circular(isLeft ? 0 : 8),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : primaryBlue,
              ),
            ),
          ),
        ),
      );
    }),
  );

  void _handleRegister() {
    // ✅ COMPREHENSIVE VALIDATION USING FORM VALIDATORS
    final errors = FormValidators.validateRegistration(
      name: nameController.text,
      email: emailController.text,
      phone: phoneController.text,
      password: passwordController.text,
      license: licenseController.text,
      gender: selectedGender.value,
      hospitalId: controller.selectedHospitalId.value,
      role: controller.selectedRole.value,
    );

    if (errors.isNotEmpty) {
      // Show first error
      final firstError = errors.values.first;
      _showError(firstError);
      return;
    }

    // ✅ All validations passed
    controller.startRegistration(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      license: licenseController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      gender: selectedGender.value,
    );
  }

  void _showError(String msg) {
    Get.snackbar(
      'missing_information'.tr,
      msg,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
    );
  }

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

  // ✅ NEW: Validated Input Field with Error Display and Helper Text
  Widget _buildValidatedInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required RxString errorRx,
    required String helperText,
    TextInputType inputType = TextInputType.text,
    int? maxLength,
  }) =>
      Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: inputType,
              maxLength: maxLength,
              style: const TextStyle(fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: Colors.grey.shade600),
                hintText: hint,
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.bold,
                ),
                counterText: maxLength != null ? "${controller.text.length}/$maxLength" : "",
                counterStyle: const TextStyle(fontSize: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: errorRx.value.isEmpty ? primaryBlue : Colors.red,
                    width: 2.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: errorRx.value.isEmpty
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
                helperText,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            // ✅ Error Message (shown only if there's an error)
            if (errorRx.value.isNotEmpty)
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
                        errorRx.value,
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
      );

  // ✅ NEW: Enhanced Password Input with Strength Indicator
  Widget _buildPasswordInput() => Obx(
    () {
      final strength = passwordStrength;
      return Column(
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
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              hintText: 'minimum_8_chars'.tr,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontWeight: FontWeight.bold,
              ),
              counterText: "",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: passwordError.value.isEmpty ? primaryBlue : Colors.red,
                  width: 2.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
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
          // ✅ Password Strength Indicator
          if (passwordController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (strength['percent'] as double),
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation(
                              Color(strength['color'] as int),
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strength['strength'].toString(),
                        style: TextStyle(
                          color: Color(strength['color'] as int),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          // ✅ Helper Text
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              FormValidators.getPasswordHelper(),
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.4,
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
      );
    },
  );
}
