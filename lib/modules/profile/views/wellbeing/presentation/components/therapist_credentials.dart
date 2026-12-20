import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';

/// -------------------- VIEW --------------------

class TherapistCredentialSetup extends StatefulHookConsumerWidget {
  const TherapistCredentialSetup({super.key});

  @override
  ConsumerState<TherapistCredentialSetup> createState() =>
      _TherapistCredentialSetupState();
}

class _TherapistCredentialSetupState
    extends ConsumerState<TherapistCredentialSetup> {
  // sample options – replace with your source
  final List<String> qualOptions = const [
    'BSc Psychology',
    'BSc Sociology & Anthropology',
    'MSc Clinical Psychology',
    'PsyD',
    'PhD',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(credentialsProvider);
    final vm = ref.read(credentialsProvider.notifier);

    // controllers
    final qualCtrl = useTextEditingController(text: st.highestQual ?? '');
    final licCtrl = useTextEditingController(text: st.licenseNumber ?? '');
    final issuingCtrl = useTextEditingController(text: st.issuingBody ?? '');

    // sync text → state
    useEffect(() {
      void s1() => vm.update({'highestQual': _valOrNull(qualCtrl.text)});
      void s2() => vm.update({'licenseNumber': _valOrNull(licCtrl.text)});
      void s3() => vm.update({'issuingBody': _valOrNull(issuingCtrl.text)});
      qualCtrl.addListener(s1);
      licCtrl.addListener(s2);
      issuingCtrl.addListener(s3);
      return () {
        qualCtrl.removeListener(s1);
        licCtrl.removeListener(s2);
        issuingCtrl.removeListener(s3);
      };
    }, [qualCtrl, licCtrl, issuingCtrl]);

    Future<void> pickLicence() async {
      final file = await _pickDoc();
      if (file != null) vm.update({'licenceFile': file});
    }

    Future<void> pickId() async {
      final file = await _pickDoc();
      if (file != null) vm.update({'idFile': file});
    }

    bool isValid() {
      final q = st.highestQual?.trim().isNotEmpty ?? false;
      final n = st.licenseNumber?.trim().isNotEmpty ?? false;
      final b = st.issuingBody?.trim().isNotEmpty ?? false;
      final lf = st.licenceFile != null;
      final id = st.idFile != null;

      return q && n && b && lf && id;
    }

    String? firstMissingField() {
      if (st.highestQual?.trim().isNotEmpty != true) {
        return "Please select or enter your highest qualification.";
      }

      if (st.licenseNumber?.trim().isNotEmpty != true) {
        return "Please enter your licensing/certification number.";
      }

      if (st.issuingBody?.trim().isNotEmpty != true) {
        return "Please enter the issuing body.";
      }

      if (st.licenceFile == null) {
        return "Please upload your license/certificate.";
      }

      if (st.idFile == null) {
        return "Please upload your proof of identity.";
      }

      return null; // all good
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: EdgeInsets.fromLTRB(
          Constants.pageHorizontalPadding,
          10.h,
          Constants.pageHorizontalPadding,
          20.h,
        ),
        child: SwipeButton(
          text: "Continue",
          width: 1.sw,
          onClick: isValid() && !st.submitting
              ? () {
                  Get.toNamed(Routes.therapistApproach);
                }
              : () {
                  final msg = firstMissingField() ??
                      "Please complete all required fields before continuing.";
                  ToastNotification.showSimpleNotification(title: msg);
                },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
          vertical: 40.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.xLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: SizedBox(
                    height: 40.h,
                    width: 40.w,
                    child: Center(
                      child: SvgPicture.asset(
                        AppImage.mainBackIcon,
                      ),
                    ),
                  ),
                ),
                CustomText(
                  text: "3 of 4",
                  size: 16.sp,
                  color: context.ashColor,
                  weight: FontWeight.w700,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomText(
              text: "Credentials &\nQualifications",
              size: HelperFunctions.isTabletDevice(context) ? 34.sp : 30.sp,
              weight: FontWeight.w700,
              color: context.blackColor,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.small),
            CustomText(
              text: 'Please note that this information will be verified.',
              size: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
              weight: FontWeight.w400,
              color: context.ashColor,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.medium),
            // (Use a text field but you can swap to a dropdown)
            CustomLabelTextField(
              labelText: "Highest Educational Qualification",
              hintText: "Select highest qualification",
              isRequired: true,
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: qualCtrl,
              padding: EdgeInsets.only(
                left: 15.w,
                right: 2.w,
                top: 0.h,
                bottom: 0.h,
              ),
              suffixIcon: PopupMenuButton<String>(
                padding: EdgeInsetsGeometry.only(
                  right: 1.w,
                  top: 5.h,
                  bottom: 5.h,
                ),
                icon: SvgPicture.asset(
                  AppImage.dropDown,
                  height: 50.h,
                  width: 50.w,
                ),
                onSelected: (v) {
                  qualCtrl.text = v;
                  vm.update({'highestQual': v});
                },
                itemBuilder: (context) => qualOptions
                    .map(
                      (e) => PopupMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
              ),
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Licensing/Certification Number *
            CustomLabelTextField(
              labelText: "Licensing/Certification Number",
              hintText: "Enter Licensing/Certification Number",
              isRequired: true,
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: licCtrl,
              textInputForm: [
                LengthLimitingTextInputFormatter(40),
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Issuing Body *
            CustomLabelTextField(
              labelText: "Issuing Body",
              hintText: "Enter Issuing Body",
              isRequired: true,
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: issuingCtrl,
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Upload License/Certificate *
            CustomText(
              text: "Upload License/Certificate",
              color: context.blackColor,
              size: 13.sp,
              weight: FontWeight.w600,
            ),
            addVerticalSpacing(8),
            _UploadCard(
              onTap: pickLicence,
              file: st.licenceFile,
              okColor: HexColor("#25C685"), // green dashed like the mock
              hintLabel: "Click to upload",
              subHint: "PDF, PNG, JPG or PDF (max. 800×400px)",
              iconAsset: AppImage.pdfIcon,
            ),
            addVerticalSpacing(AppSpacing.medium),
            // Upload Proof of Identity *
            CustomText(
              text: "Upload Proof of Identity (e.g., passport or ID card)",
              color: context.blackColor,
              size: 13.sp,
              weight: FontWeight.w600,
            ),
            addVerticalSpacing(8),
            _UploadCard(
              onTap: pickId,
              file: st.idFile,
              okColor: HexColor("#25C685"),
              hintLabel: "Click to upload",
              subHint: "PDF, PNG, JPG or PDF (max. 800×400px)",
              iconAsset: AppImage.documentIcon,
            ),

            addVerticalSpacing(AppSpacing.large),
          ],
        ),
      ),
    );
  }

  Future<PlatformFile?> _pickDoc() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
      withReadStream: true,
    );
    if (res == null || res.files.isEmpty) return null;
    return res.files.first;
  }

  String? _valOrNull(String v) {
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
}

/// ------------- Upload card -------------
class _UploadCard extends StatelessWidget {
  final VoidCallback onTap;
  final PlatformFile? file;
  final Color okColor;
  final String hintLabel;
  final String subHint;
  final String iconAsset;

  const _UploadCard({
    required this.onTap,
    required this.file,
    required this.okColor,
    required this.hintLabel,
    required this.subHint,
    required this.iconAsset,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = file != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: DottedBorderWrapper(
        color: hasFile ? okColor : context.borderColor,
        radius: 12.r,
        strokeWidth: 2,
        dashLength: 6,
        dashGap: 4,
        child: Center(
          child: hasFile
              ? _UploadedPreview(
                  file: file!,
                  okColor: okColor,
                  iconAsset: iconAsset,
                )
              : _UploadPlaceholder(
                  hintLabel: hintLabel,
                  subHint: subHint,
                ),
        ),
      ),
    );
  }
}

class _UploadPlaceholder extends StatelessWidget {
  final String hintLabel;
  final String subHint;
  const _UploadPlaceholder({
    required this.hintLabel,
    required this.subHint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(10.sp),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.greyColor,
          ),
          child: SvgPicture.asset(
            AppImage.uploadIcon,
            height: 30.h,
            width: 30.w,
          ),
        ),
        addVerticalSpacing(8),
        CustomText(
          text: hintLabel,
          size: 14.sp,
          weight: FontWeight.w600,
          color: context.textBlackColor,
        ),
        addVerticalSpacing(6),
        CustomText(
          text: subHint,
          size: 11.sp,
          color: context.ashColor,
        ),
      ],
    );
  }
}

class _UploadedPreview extends StatelessWidget {
  final PlatformFile file;
  final Color okColor;
  final String iconAsset;

  const _UploadedPreview({
    required this.file,
    required this.okColor,
    required this.iconAsset,
  });

  @override
  Widget build(BuildContext context) {
    final name = file.name;
    final isPdf = name.toLowerCase().endsWith('.pdf');

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        isPdf
            ? Image.asset(
                AppImage.pdfIcon,
                height: 40.h,
                width: 40.w,
              )
            : SvgPicture.asset(
                AppImage.pngIcon,
                height: 40.h,
                width: 40.w,
              ),
        addVerticalSpacing(10),
        CustomText(
          text: "PDF, PNG, JPG or PDF (max. 800×400px)",
          size: 12.sp,
          color: context.textBlackColor,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(4),
        CustomText(
          text: "($name)",
          size: 11.sp,
          color: context.ashColor,
        ),
      ],
    );
  }
}

class DottedBorderWrapper extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;

  const DottedBorderWrapper({
    super.key,
    required this.child,
    required this.radius,
    required this.color,
    this.strokeWidth = 1.5,
    this.dashLength = 6,
    this.dashGap = 4,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: color,
        strokeWidth: strokeWidth,
        radius: radius,
        dashLength: dashLength,
        dashGap: dashGap,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 40.h),
          color: Colors.transparent,
          child: child,
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double dashGap;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height,
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final dashPath = _createDashedPath(path, dashLength, dashGap);
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

  /// Generate dashed path from a given path
  Path _createDashedPath(Path source, double dashLength, double dashGap) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double nextDashEnd = distance + dashLength;
        final bool isLast = nextDashEnd > metric.length;
        dest.addPath(
          metric.extractPath(distance, isLast ? metric.length : nextDashEnd),
          Offset.zero,
        );
        distance = nextDashEnd + dashGap;
      }
    }
    return dest;
  }
}
