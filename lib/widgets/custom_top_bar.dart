import 'package:flutter/material.dart';
import 'package:foodify/consts/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// Reusable "app bar" for screens where you don't want Flutter's default
/// AppBar look (no back-arrow-auto-added, no default elevation, full
/// control over spacing). Used here for onboarding, but you'll reuse it
/// on home/profile too by just changing the `trailing` widget.
///
/// Trick: implementing PreferredSizeWidget means you can still drop this
/// straight into `Scaffold(appBar: CustomTopBar(...))` like a normal
/// AppBar — you get Scaffold's built-in safe-area + layout handling free.
class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showLogo;
  final String text;
  const CustomTopBar({
    super.key,
    this.showLogo = true,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
       child: AppBar(
         automaticallyImplyLeading: false,
         backgroundColor: Colors.white,
         title: Image.asset('assets/images/logo.png',
           height: 23.25,
           width: 34,
           fit: BoxFit.contain,
         ),
         centerTitle: true,

         actions: [
           Padding(
             padding: const EdgeInsets.only(right: 35),
             child: InkWell(
               onTap: () {
                // Get.to(ProfileScreen());
               },
               child: Text(
                 text,
                 style:  GoogleFonts.montserrat(
                   color: AppColors.logoColor,
                   fontSize: 16,
                   fontWeight: FontWeight.w700,
                 ),

               ),
               ),
             ),

         ],
       ),
      //
      // Padding(
      //   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      //   child: Row(
      //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //     children: [
      //
      //         title: Image.asset('assets/images/logo.png', height: 26)
      //
      //         //const SizedBox(),
      //       // AnimatedSwitcher: when trailing goes from "Skip" to null
      //       // (on the last page), it fades out smoothly instead of
      //
      //     ],
      //   ),
      // ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
