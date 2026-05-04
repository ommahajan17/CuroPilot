import 'package:get/get.dart';

class MainController extends GetxController {
  // Observes the active tab on the Bottom Navigation Bar
  // 0 = Home, 1 = Cases, 2 = Notifications, 3 = Profile
  var currentIndex = 0.obs;

  // Globally accessible function to switch tabs
  void changeTab(int index) {
    currentIndex.value = index;
  }
}