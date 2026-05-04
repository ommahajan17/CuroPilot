import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Controller/language_controller.dart';
import '../../Localization/app_translations.dart';
import '../../Controller/profile_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final controller = Get.put(ProfileController());
  final languageController = Get.find<LanguageController>();

  final Color primaryBlue = const Color(0xFF2E6FF3);
  final Color darkBlue = const Color(0xFF143B86);
  final Color emergencyRed = const Color(0xFFD32F2F);
  final Color bgGray = const Color(0xFFF4F6FB);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: bgGray,
      body: Obx(() {
        if (controller.isLoading.value ||
            controller.currentUser.value == null) {
          return Center(child: CircularProgressIndicator(color: primaryBlue));
        }

        final user = controller.currentUser.value!;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- 1. IMMERSIVE PHOTO HEADER ---
            SliverAppBar(
              expandedHeight: size.height * 0.35,
              floating: false,
              pinned: true,
              backgroundColor: primaryBlue,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryBlue, darkBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: controller.uploadProfilePicture,
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.white,
                                  backgroundImage:
                                      controller
                                              .localProfileImagePath
                                              .value
                                              .isNotEmpty
                                          ? FileImage(
                                            File(
                                              controller
                                                  .localProfileImagePath
                                                  .value,
                                            ),
                                          )
                                          : null,
                                  child:
                                      controller
                                              .localProfileImagePath
                                              .value
                                              .isEmpty
                                          ? const Icon(
                                            Icons.person,
                                            size: 55,
                                            color: Color(0xFF2E6FF3),
                                          )
                                          : null,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  color: primaryBlue,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            user.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            user.role.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blue.shade100,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                user.status == 'active'
                                    ? Colors.greenAccent.withOpacity(0.2)
                                    : Colors.orangeAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color:
                                  user.status == 'active'
                                      ? Colors.greenAccent
                                      : Colors.orangeAccent,
                            ),
                          ),
                          child: Text(
                            'account_status'.trParams({
                              'status': user.status.toUpperCase(),
                            }),
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // --- 2. PROFILE DETAILS CONTENT ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==========================================
                    // PERSONAL INFORMATION (EDITABLE)
                    // ==========================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: _AnimatedSection(
                            delay: 0,
                            child: _buildSectionTitle(
                              'personal_information'.tr,
                            ),
                          ),
                        ),
                        _AnimatedSection(
                          delay: 0,
                          child: TextButton.icon(
                            onPressed: _showEditPersonalSheet,
                            icon: Icon(
                              Icons.edit_rounded,
                              size: 16,
                              color: primaryBlue,
                            ),
                            label: Text(
                              'edit'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    _AnimatedSection(
                      delay: 1,
                      child: _buildInfoCard(
                        Icons.person_rounded,
                        'full_legal_name'.tr,
                        user.name,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 2,
                      child: _buildInfoCard(
                        Icons.phone_rounded,
                        'mobile_number'.tr,
                        user.phone,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 3,
                      child: _buildInfoCard(
                        Icons.wc_rounded,
                        'biological_sex'.tr,
                        user.gender.isEmpty ? 'not_specified'.tr : user.gender,
                      ),
                    ),

                    const SizedBox(height: 25),
                    _AnimatedSection(
                      delay: 4,
                      child: const Divider(thickness: 2, color: Colors.black12),
                    ),
                    const SizedBox(height: 10),

                    // ==========================================
                    // ACCOUNT & SECURITY (EDITABLE)
                    // ==========================================
                    _AnimatedSection(
                      delay: 5,
                      child: _buildSectionTitle('account_security'.tr),
                    ),
                    _AnimatedSection(
                      delay: 6,
                      child: _buildActionCard(
                        Icons.email_rounded,
                        'registered_email'.tr,
                        user.email,
                        () => _showSecuritySheet(isEmail: true),
                      ),
                    ),
                    _AnimatedSection(
                      delay: 7,
                      child: _buildActionCard(
                        Icons.lock_rounded,
                        'login_password'.tr,
                        'tap_update_password'.tr,
                        () => _showSecuritySheet(isEmail: false),
                      ),
                    ),

                    const SizedBox(height: 25),
                    _AnimatedSection(
                      delay: 8,
                      child: const Divider(thickness: 2, color: Colors.black12),
                    ),
                    const SizedBox(height: 10),

                    // ==========================================
                    // PROFESSIONAL CREDENTIALS (LOCKED)
                    // ==========================================
                    _AnimatedSection(
                      delay: 9,
                      child: _buildSectionTitle(
                        'professional_credentials_locked'.tr,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 10,
                      child: _buildInfoCard(
                        Icons.badge_rounded,
                        'medical_license_id'.tr,
                        user.license,
                        isLocked: true,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 11,
                      child: _buildInfoCard(
                        Icons.work_history_rounded,
                        'system_role'.tr,
                        user.role.toUpperCase(),
                        isLocked: true,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 12,
                      child: _buildInfoCard(
                        Icons.local_hospital_rounded,
                        'assigned_hospital'.tr,
                        controller.hospitalName.value,
                        isLocked: true,
                      ),
                    ),
                    _AnimatedSection(
                      delay: 13,
                      child: _buildInfoCard(
                        Icons.airport_shuttle_rounded,
                        'ambulance_unit'.tr,
                        controller.assignedAmbulance.value,
                        isLocked: true,
                        highlightColor: Colors.orange.shade700,
                      ),
                    ),

                    const SizedBox(height: 25),
                    _AnimatedSection(
                      delay: 14,
                      child: const Divider(thickness: 2, color: Colors.black12),
                    ),
                    const SizedBox(height: 10),
                    _AnimatedSection(
                      delay: 15,
                      child: _buildSectionTitle('app_language'.tr),
                    ),
                    _AnimatedSection(
                      delay: 16,
                      child: Obx(
                        () => _buildActionCard(
                          Icons.language_rounded,
                          'language'.tr,
                          languageController.currentLanguageLabel,
                          _showLanguageSheet,
                        ),
                      ),
                    ),

                    if (user.lastLogin != null) ...[
                      const SizedBox(height: 25),
                      _AnimatedSection(
                        delay: 17,
                        child: Center(
                          child: Text(
                            'last_active'.trParams({
                              'time': DateFormat(
                                'dd MMM yyyy, hh:mm a',
                              ).format(user.lastLogin!),
                            }),
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // ==========================================
                    // LOGOUT BUTTON
                    // ==========================================
                    _AnimatedSection(
                      delay: 18,
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide(color: emergencyRed, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          icon: Icon(Icons.logout_rounded, color: emergencyRed),
                          label: Text(
                            'secure_logout'.tr,
                            style: TextStyle(
                              color: emergencyRed,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                          onPressed: controller.handleLogout,
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // --- STANDARD UI WIDGETS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0, top: 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 16,
            color: primaryBlue,
            margin: const EdgeInsets.only(right: 8),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.grey.shade700,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String title,
    String value, {
    bool isLocked = false,
    Color? highlightColor,
  }) {
    Color iconColor = highlightColor ?? primaryBlue;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          if (isLocked)
            Icon(
              Icons.lock_outline_rounded,
              color: Colors.grey.shade300,
              size: 18,
            ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryBlue.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: primaryBlue, size: 22),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.edit_rounded, color: primaryBlue, size: 20),
          ],
        ),
      ),
    );
  }

  // --- BOTTOM SHEETS ---

  void _showEditPersonalSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'edit_personal_info'.tr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: primaryBlue,
                ),
              ),
              const SizedBox(height: 25),

              _buildFieldLabel('full_legal_name'.tr),
              TextField(
                controller: controller.nameController,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: _decor(Icons.person),
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('mobile_number'.tr),
              TextField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: _decor(Icons.phone).copyWith(counterText: ""),
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('biological_sex'.tr),
              Obx(
                () => DropdownButtonFormField<String>(
                  value:
                      controller.selectedGender.value.isEmpty
                          ? null
                          : controller.selectedGender.value,
                  decoration: _decor(Icons.wc),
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
                  onChanged: (val) => controller.selectedGender.value = val!,
                ),
              ),
              const SizedBox(height: 35),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                    onPressed:
                        controller.isUpdating.value
                            ? null
                            : controller.updatePersonalDetails,
                    child:
                        controller.isUpdating.value
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              'save_changes'.tr,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showSecuritySheet({required bool isEmail}) {
    controller.currentPasswordController.clear();
    controller.newEmailController.clear();
    controller.newPasswordController.clear();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.only(
          top: 25,
          left: 25,
          right: 25,
          bottom: 40,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Icon(Icons.security_rounded, color: emergencyRed),
                  const SizedBox(width: 10),
                  Text(
                    isEmail
                        ? 'update_login_email'.tr
                        : 'update_login_password'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              _buildFieldLabel('current_password_required'.tr),
              TextField(
                controller: controller.currentPasswordController,
                obscureText: true,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: _decor(Icons.lock_outline),
              ),
              const SizedBox(height: 20),

              if (isEmail) ...[
                _buildFieldLabel('new_login_email'.tr),
                TextField(
                  controller: controller.newEmailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  decoration: _decor(Icons.email_rounded),
                ),
              ] else ...[
                _buildFieldLabel('new_password_min'.tr),
                TextField(
                  controller: controller.newPasswordController,
                  obscureText: true,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  decoration: _decor(Icons.lock_reset_rounded),
                ),
              ],

              const SizedBox(height: 35),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emergencyRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                    onPressed:
                        controller.isUpdating.value
                            ? null
                            : () => controller.updateAuthCredentials(
                              isEmailUpdate: isEmail,
                            ),
                    child:
                        controller.isUpdating.value
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              'authenticate_update'.tr,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.0,
                              ),
                            ),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showLanguageSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'choose_language'.tr,
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: AppTranslations.productionLanguages.length,
                  separatorBuilder:
                      (_, __) => Divider(color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final language = AppTranslations.productionLanguages[index];
                    return Obx(() {
                      final selected =
                          languageController
                              .selectedLocale
                              .value
                              .languageCode ==
                          language.locale.languageCode;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selected ? primaryBlue : Colors.grey.shade400,
                        ),
                        title: Text(
                          language.nativeLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Text(language.label),
                        onTap: () {
                          languageController.changeLanguage(language.locale);
                          Get.back();
                        },
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0, left: 2.0),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: primaryBlue,
        letterSpacing: 0.5,
      ),
    ),
  );
  InputDecoration _decor(IconData i) => InputDecoration(
    prefixIcon: Icon(i, color: Colors.grey.shade500),
    filled: true,
    fillColor: const Color(0xFFF4F6FB),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: primaryBlue, width: 2),
    ),
  );
}

class _AnimatedSection extends StatelessWidget {
  final Widget child;
  final int delay;
  const _AnimatedSection({required this.child, required this.delay});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: Duration(milliseconds: 300 + (delay * 30)),
    curve: Curves.easeOut,
    builder:
        (context, value, cw) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: cw,
          ),
        ),
    child: child,
  );
}
