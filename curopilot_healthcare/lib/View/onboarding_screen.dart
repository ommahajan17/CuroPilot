import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';

import 'login_page_view.dart';
import '../widgets/onboarding_video_widget.dart';
import '../Controller/notification_controller.dart'; // 🔥 Required to trigger FCM

class OnboardingController extends GetxController {
  var currentPage = 0.obs;
  final box = GetStorage();

  var camera = false.obs;
  var mic = false.obs;
  var location = false.obs;
  var notification = false.obs;

  bool get allGranted =>
      camera.value && mic.value && location.value && notification.value;

  void setPage(int index) => currentPage.value = index;

  void next(PageController controller) {
    if (currentPage.value == 3 && !allGranted) {
      Get.snackbar(
        "Permissions Required",
        "Please grant all hardware permissions to ensure the app works during an emergency.",
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    if (currentPage.value < 4) {
      controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      finish();
    }
  }

  void previous(PageController controller) {
    if (currentPage.value > 0) {
      controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip(PageController controller) => controller.animateToPage(
    3,
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeInOut,
  );

  Future<void> requestAllPermissions() async {
    if (!camera.value) {
      camera.value = (await Permission.camera.request()).isGranted;
    }
    if (!mic.value) {
      mic.value = (await Permission.microphone.request()).isGranted;
    }
    if (!location.value) {
      location.value = (await Permission.location.request()).isGranted;
    }
    if (!notification.value) {
      notification.value = (await Permission.notification.request()).isGranted;
    }
    _savePermissions();
  }

  Future<void> requestSinglePermission(String type) async {
    if (type == 'camera') {
      camera.value = (await Permission.camera.request()).isGranted;
    }
    if (type == 'mic') {
      mic.value = (await Permission.microphone.request()).isGranted;
    }
    if (type == 'location') {
      location.value = (await Permission.location.request()).isGranted;
    }
    if (type == 'notification') {
      notification.value = (await Permission.notification.request()).isGranted;
    }
    _savePermissions();
  }

  void _savePermissions() {
    box.write('camera', camera.value);
    box.write('mic', mic.value);
    box.write('location', location.value);
    box.write('notification', notification.value);
  }

  void finish() {
    box.write('first_time', false);

    // 🔥 CRITICAL: Trigger FCM Setup now that permissions are explicitly granted
    if (notification.value) {
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().setupFCMConnection();
      }
    }

    Get.offAll(() => const LoginView(), transition: Transition.fadeIn);
  }
}

class OnboardingView extends StatelessWidget {
  OnboardingView({super.key});
  final controller = Get.put(OnboardingController());
  final PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Obx(
        () => Stack(
          children: [
            _background(controller.currentPage.value),
            SafeArea(
              child: Column(
                children: [
                  _topBar(size.width),
                  Expanded(
                    child: PageView(
                      controller: pageController,
                      onPageChanged: controller.setPage,
                      children: [
                        _basePage(
                          size.width,
                          child: _intro(size.width, size.height),
                        ),
                        _basePage(
                          size.width,
                          child: _video(size.width, size.height),
                        ),
                        _basePage(
                          size.width,
                          child: _feature(size.width, size.height),
                        ),
                        _basePage(
                          size.width,
                          child: _permissions(size.width, size.height),
                        ),
                        _basePage(
                          size.width,
                          child: _ready(size.width, size.height),
                        ),
                      ],
                    ),
                  ),
                  if (controller.currentPage.value != 4)
                    _bottom(size.width, size.height, pageController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _background(int page) {
    final gradients = [
      const [Color(0xFF0B1F4D), Color(0xFF163D8F)],
      const [Color(0xFF0A2540), Color(0xFF1E4FBF)],
      const [Color(0xFF42275A), Color(0xFF734B6D)],
      const [Color(0xFF1E3C72), Color(0xFF2A5298)],
      const [Color(0xFF11998E), Color(0xFF38EF7D)],
    ];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradients[page],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _topBar(double width) => Padding(
    padding: EdgeInsets.symmetric(horizontal: width * 0.05),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        controller.currentPage.value > 0
            ? IconButton(
              onPressed: () => controller.previous(pageController),
              icon: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: width * 0.06,
              ),
            )
            : SizedBox(width: width * 0.1),
        controller.currentPage.value != 4
            ? TextButton(
              onPressed: () => controller.skip(pageController),
              child: Text(
                "Skip",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
            : SizedBox(width: width * 0.15),
      ],
    ),
  );

  Widget _basePage(double width, {required Widget child}) => Center(
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * (width >= 600 ? 0.12 : 0.06),
      ),
      child: SingleChildScrollView(child: child),
    ),
  );

  Widget _intro(double w, double h) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Lottie.asset('assets/lotties/ambulance.json', height: h * 0.35),
      SizedBox(height: h * 0.03),
      Text(
        "CuroPilot",
        style: TextStyle(
          fontSize: w * 0.09,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
      SizedBox(height: h * 0.015),
      Text(
        "Real-time emergency coordination\nsaving critical minutes",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: w * 0.045,
          color: Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _video(double w, double h) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(height: h * 0.02),
      SizedBox(height: h * 0.35, child: const OnboardingVideo()),
      SizedBox(height: h * 0.03),
      Text(
        "Live Ambulance Streaming",
        style: TextStyle(
          fontSize: w * 0.06,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      SizedBox(height: h * 0.015),
      Text(
        "Doctors assist paramedics in real-time\nbefore reaching hospital",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: w * 0.045,
          color: Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _feature(double w, double h) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Lottie.asset('assets/lotties/ai.json', height: h * 0.4),
      SizedBox(height: h * 0.02),
      Text(
        "AI Smart Triage",
        style: TextStyle(
          fontSize: w * 0.065,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      SizedBox(height: h * 0.01),
      Text(
        "Instant severity detection\nand best hospital recommendation",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: w * 0.045,
          color: Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _permissions(double w, double h) {
    return Obx(
      () => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/lotties/Allow_Permission.json',
            height: h * 0.25,
          ),
          SizedBox(height: h * 0.02),
          Text(
            "Enable Permissions",
            style: TextStyle(
              fontSize: w * 0.065,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: h * 0.03),
          _permItem(
            "Camera Access",
            controller.camera.value,
            w,
            () => controller.requestSinglePermission('camera'),
          ),
          _permItem(
            "Microphone Access",
            controller.mic.value,
            w,
            () => controller.requestSinglePermission('mic'),
          ),
          _permItem(
            "GPS Location",
            controller.location.value,
            w,
            () => controller.requestSinglePermission('location'),
          ),
          _permItem(
            "Push Notifications",
            controller.notification.value,
            w,
            () => controller.requestSinglePermission('notification'),
          ),
          SizedBox(height: h * 0.04),
          SizedBox(
            width: double.infinity,
            height: h * 0.065,
            child: ElevatedButton(
              onPressed: controller.requestAllPermissions,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Grant All Access",
                style: TextStyle(
                  fontSize: w * 0.045,
                  color: const Color(0xFF1E3C72),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _permItem(
    String text,
    bool granted,
    double width,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: granted ? Colors.greenAccent : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          granted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: granted ? Colors.greenAccent : Colors.white,
        ),
        title: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: width * 0.045,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _ready(double w, double h) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Lottie.asset('assets/lotties/Success.json', height: h * 0.3),
      SizedBox(height: h * 0.02),
      Text(
        "You're Ready!",
        style: TextStyle(
          fontSize: w * 0.07,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      SizedBox(height: h * 0.015),
      Text(
        "Start emergency in seconds\nand save lives faster",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: w * 0.045,
          color: Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: h * 0.04),
      SizedBox(
        width: double.infinity,
        height: h * 0.07,
        child: ElevatedButton(
          onPressed: controller.finish,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            "🚑 Let's Start",
            style: TextStyle(fontSize: w * 0.045, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ],
  );

  Widget _bottom(double w, double h, PageController ctrl) => Padding(
    padding: EdgeInsets.all(w * 0.05),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: List.generate(
            5,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.only(right: w * 0.015),
              width: controller.currentPage.value == i ? w * 0.06 : w * 0.02,
              height: h * 0.01,
              decoration: BoxDecoration(
                color:
                    controller.currentPage.value == i
                        ? Colors.white
                        : Colors.white38,
                borderRadius: BorderRadius.circular(w * 0.05),
              ),
            ),
          ),
        ),
        SizedBox(
          height: h * 0.06,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => controller.next(ctrl),
            child: Text(
              controller.currentPage.value == 4 ? "Start" : "Next",
              style: TextStyle(
                fontSize: w * 0.04,
                color: const Color(0xFF0B1F4D),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
