import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class SwipeDisclaimerBox extends StatelessWidget {
  final VoidCallback? onClose;
  final Widget? attachment;

  const SwipeDisclaimerBox({
    super.key,
    this.onClose,
    this.attachment,
  });

  @override
  Widget build(BuildContext context) {
    final double radius = 24.r;
    final double waveHeight = 80.h;

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Card background + scrollable content
          Container(
            color: HexColor("#32174C"), // deep purple
            padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 28.h + waveHeight),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  addVerticalSpacing(40),
                  Text(
                    "Professional Conduct &\nScope Acknowledgement",
                    style: GoogleFonts.lato(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  addVerticalSpacing(20),

                  // Body copy — compact paragraphs
                  Text(
                    "As a SoulSwipe-affiliated therapist or emotional coach:",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),
                  Text(
                    "I acknowledge that I am not licensed through this platform to diagnose, treat, or prescribe.",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),
                  Text(
                    "I will not use protected clinical terms such as “depression,” “trauma,” “personality disorder,” or “therapy treatment.”",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),
                  Text(
                    "I agree to operate strictly within the SoulSwipe Support Framework, focused on:",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),

                  // “Bullets” as 3 compact lines
                  Text(
                    "Active listening\nHealthy communication\nRelationship growth guidance",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),
                  Text(
                    "I will escalate any emergency or clinical case to the internal team or refer users to proper medical channels.",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  addVerticalSpacing(10),
                  Text(
                    "I agree to keep session logs professional, neutral, and free from clinical labelling.",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Close button
          Positioned(
            top: 14.h,
            right: 14.w,
            child: Material(
              color: Colors.white,
              elevation: 2,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClose ?? () => Navigator.of(context).maybePop(),
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Icon(
                    Icons.close,
                    size: 20.sp,
                    color: HexColor("#2C0F4A"),
                  ),
                ),
              ),
            ),
          ),

          // Bottom wave decoration (anchored inside the card)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: waveHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Background wave
                IgnorePointer(
                  child: Image.asset(
                    AppImage.transparentBottomShape,
                    fit: BoxFit.fill,
                    width: double.infinity,
                    height: waveHeight,
                    filterQuality: FilterQuality.low,
                  ),
                ),

                // Attachment on top of the wave
                if (attachment != null)
                  Padding(
                    padding: EdgeInsets.only(
                      top: 10.h,
                      left: 20.w,
                      right: 20.w,
                    ),
                    child: attachment!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SwipeBookingDisclaimerBox extends StatelessWidget {
  final VoidCallback? onClose;
  final Widget? attachment;

  const SwipeBookingDisclaimerBox({
    super.key,
    this.onClose,
    this.attachment,
  });

  @override
  Widget build(BuildContext context) {
    final double radius = 24.r;
    final double waveHeight = 80.h;

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Main content background
          Container(
            color: HexColor("#32174C"),
            padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 28.h + waveHeight),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  addVerticalSpacing(40),

                  // Title
                  Text(
                    "Disclaimer",
                    style: GoogleFonts.lato(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),

                  addVerticalSpacing(12),

                  // Warning icon + heading
                  Row(
                    children: [
                      Text(
                        "✋ Important Notice",
                        style: GoogleFonts.lato(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  addVerticalSpacing(14),

                  // Paragraphs
                  _disclaimerText(
                    "SoulSwipe therapists do not provide medical diagnoses, treatment, or clinical therapy.",
                  ),
                  addVerticalSpacing(12),

                  _disclaimerText(
                    "Our support professionals follow a custom SoulSwipe Well-being Framework designed for emotional support, personal development, and healthy dating insights.",
                  ),
                  addVerticalSpacing(12),

                  _disclaimerText(
                    "They are not licensed to use protected mental health terms (e.g., depression, PTSD, BPD) or administer clinical interventions.",
                  ),
                  addVerticalSpacing(12),

                  _disclaimerText(
                    "Crisis or emergency cases will be referred to licensed professionals or authorities. Please contact a certified mental health service if you're in distress.",
                  ),
                ],
              ),
            ),
          ),

          // Close Button
          Positioned(
            top: 14.h,
            right: 14.w,
            child: Material(
              color: Colors.white,
              elevation: 2,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClose ?? () => Navigator.of(context).maybePop(),
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Icon(
                    Icons.close,
                    size: 20.sp,
                    color: HexColor("#2C0F4A"),
                  ),
                ),
              ),
            ),
          ),

          // Bottom wave shape
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: waveHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                IgnorePointer(
                  child: Image.asset(
                    AppImage.transparentBottomShape,
                    fit: BoxFit.fill,
                    width: double.infinity,
                    height: waveHeight,
                  ),
                ),
                if (attachment != null)
                  Padding(
                    padding: EdgeInsets.only(
                      top: 10.h,
                      left: 20.w,
                      right: 20.w,
                    ),
                    child: attachment!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _disclaimerText(String text) {
    return Text(
      text,
      style: GoogleFonts.lato(
        fontSize: 15.sp,
        height: 1.5,
        color: Colors.white.withValues(alpha: .95),
      ),
    );
  }
}
