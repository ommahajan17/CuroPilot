// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:lottie/lottie.dart';
// import '../../Controller/auth_controller.dart';

// class OtpView extends StatefulWidget {
//   final String phone;
//   const OtpView({super.key, required this.phone});

//   @override
//   State<OtpView> createState() => _OtpViewState();
// }

// class _OtpViewState extends State<OtpView> with SingleTickerProviderStateMixin {
//   final controller = Get.find<AuthController>();
//   final otpController = TextEditingController();

//   late AnimationController _anim;
//   late Animation<double> _fade;
//   final Color primaryBlue = const Color(0xFF2E6FF3);

//   @override
//   void initState() {
//     super.initState();
//     _anim = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
//     );
//     _fade = Tween(begin: 0.0, end: 1.0).animate(_anim);
//     _anim.forward();
//   }

//   @override
//   void dispose() {
//     _anim.dispose();
//     otpController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         iconTheme: IconThemeData(color: primaryBlue),
//       ),
//       body: FadeTransition(
//         opacity: _fade,
//         child: SafeArea(
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
//               child: Column(
//                 children: [
//                   Lottie.asset(
//                     'assets/lotties/OTP.json',
//                     height: size.height * 0.25,
//                   ),
//                   Text(
//                     "Verify OTP",
//                     style: TextStyle(
//                       fontSize: size.width * 0.07,
//                       fontWeight: FontWeight.bold,
//                       color: primaryBlue,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     "Code sent to +91 ${widget.phone}",
//                     style: TextStyle(color: Colors.grey.shade600),
//                   ),
//                   const SizedBox(height: 40),

//                   TextField(
//                     controller: otpController,
//                     maxLength: 6,
//                     textAlign: TextAlign.center,
//                     keyboardType: TextInputType.number,
//                     style: TextStyle(
//                       fontSize: size.width * 0.06,
//                       letterSpacing: 8,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     decoration: InputDecoration(
//                       hintText: "------",
//                       counterText: "",
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: primaryBlue, width: 2),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 40),

//                   Obx(
//                     () => SizedBox(
//                       width: double.infinity,
//                       height: 60,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: primaryBlue,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         onPressed:
//                             controller.isLoading.value
//                                 ? null
//                                 : () {
//                                   if (otpController.text.length != 6) {
//                                     Get.snackbar(
//                                       "Error",
//                                       "Invalid OTP: Must be 6 digits",
//                                       backgroundColor: const Color(0xFFD32F2F),
//                                       colorText: Colors.white,
//                                     );
//                                     return;
//                                   }
//                                   controller.verifyOTP(
//                                     otpController.text.trim(),
//                                   );
//                                 },
//                         child:
//                             controller.isLoading.value
//                                 ? const CircularProgressIndicator(
//                                   color: Colors.white,
//                                 )
//                                 : const Text(
//                                   "VERIFY & CONTINUE",
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.bold,
//                                     letterSpacing: 1.2,
//                                   ),
//                                 ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
