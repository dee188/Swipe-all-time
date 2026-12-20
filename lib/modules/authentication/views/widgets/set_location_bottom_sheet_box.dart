import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/location/input_address_box.dart';
import 'package:swipe/core/location/models/location_details.dart';
import 'package:swipe/core/location/models/location_model_exporter.dart';
import 'package:swipe/core/location/provider/location_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class SetLocationBottomSheetBox extends StatefulHookConsumerWidget {
  final GeoLocationModel? initialAddress;

  const SetLocationBottomSheetBox({super.key, this.initialAddress});

  @override
  ConsumerState<SetLocationBottomSheetBox> createState() =>
      _SetLocationBottomSheetBoxState();
}

class _SetLocationBottomSheetBoxState
    extends ConsumerState<SetLocationBottomSheetBox> {
  bool isEditing = false;
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    if (widget.initialAddress?.formattedAddress != null) {
      _searchCtrl.text = widget.initialAddress!.formattedAddress!;
      isEditing = true;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(locationViewModelProvider.notifier)
            .fetchCurrentLocationAndAddress();
      });
    }

    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!isEditing) return;

    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = _searchCtrl.text.trim();
      if (query.isNotEmpty) {
        ref.read(locationViewModelProvider.notifier).searchLocations(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationViewModelProvider);
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    final double sheetHeight =
        MediaQuery.of(context).size.height * (isEditing ? .6.h : .4.h);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: sheetHeight,
        child: Padding(
          padding: EdgeInsets.all(10.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!isEditing) ...[
                _buildImage(locationState.isLoading, context),
                _verticalSpacing(10),
                _buildTitleText(state.isUpdatingLocation, isEditing),
                _verticalSpacing(5),
                _buildLocationText(locationState),
                _verticalSpacing(10),
                _buildActionButtons(context, ref, notifier),
                _verticalSpacing(10),
                _buildManualAddressButton(context),
              ],
              if (isEditing) ...[
                InputAddressBox(searchCtrl: _searchCtrl),
                _verticalSpacing(12),
                if ((locationState.searchLocations ?? []).isNotEmpty)
                  Expanded(
                    child: ListView.separated(
                      itemCount: locationState.searchLocations!.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final loc = locationState.searchLocations![index];
                        return ListTile(
                          title: Text(loc.formattedAddress ?? ''),
                          onTap: () {
                            _searchCtrl.text = loc.formattedAddress ?? '';
                            FocusScope.of(context).unfocus();
                          },
                        );
                      },
                    ),
                  ),
                _verticalSpacing(10),
                _buildActionButtons(context, ref, notifier),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(bool isLoading, BuildContext context) {
    final double size = context.isSmallDevice ? 90 : 105;
    return isLoading
        ? RotatingImageLoader(imagePath: AppImage.worldIcon, size: size)
        : Image.asset(AppImage.worldIcon, height: size);
  }

  Widget _buildTitleText(bool isLoading, bool isEditing) {
    final text = isEditing
        ? "Add address manually"
        : isLoading
            ? "We are getting your location"
            : "We got your location!";
    return _buildText(
      text,
      size: HelperFunctions.isTabletDevice(context) ? 15.sp : 24.sp,
      weight: FontWeight.w500,
    );
  }

  Widget _buildLocationText(LocationServiceState locationState) {
    final text =
        locationState.isLoading ? "-----" : locationState.address ?? "Unknown";
    return SizedBox(
      width: 1.sw * .5.w,
      child: _buildText(
        text,
        size: HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    AuthViewModel notifier,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        SwipeButton(
          width: 1.sw,
          text: "Continue",
          textColor: context.isDarkMode ? context.violetColor : null,
          textFontWeight: FontWeight.w600,
          onClick: () => _handleContinueButton(ref, notifier),
        ),
      ],
    );
  }

  void _handleContinueButton(WidgetRef ref, AuthViewModel notifier) async {
    log.d("::: You pressed me ::: Continue clicked");

    final locationNotifier = ref.read(locationViewModelProvider.notifier);

    final LocationDetails? details =
        await locationNotifier.getLocationDetails();

    if (details != null) {
      // Case 1: User picked a suggestion or prediction → structured location
      await notifier.updateLocation(
        lat: details.geoLocation.first,
        long: details.geoLocation.last,
        address: details.address,
        postalCode: details.postalCode,
        city: details.city,
        country: details.country,
      );
    } else {
      // Case 2: User typed a free-text address, no geo data available
      final typedAddress = _searchCtrl.text.trim();
      if (typedAddress.isEmpty) {
        ToastNotification.showSimpleNotification(
            title: "Please enter or select a location.");
        return;
      }

      log.d("::: Free text location ::: $typedAddress");

      await notifier.updateLocation(
        lat: 0, // no coordinates
        long: 0,
        address: typedAddress,
        postalCode: '',
        city: '',
        country: '',
      );
    }
  }

  Widget _buildManualAddressButton(BuildContext context) {
    return CustomTextButton(
      text: "Add manually",
      color: context.isDarkMode ? context.secondaryColor : context.violetColor,
      weight: FontWeight.w600,
      onClick: () {
        setState(() {
          isEditing = true;
        });
      },
    );
  }

  Widget _buildText(
    String text, {
    double size = 18,
    FontWeight weight = FontWeight.normal,
  }) {
    return CustomText(
      text: text,
      size: size,
      fontFamily: "Lato",
      weight: weight,
      isCenter: true,
      color: Get.context!.blackColor,
    );
  }

  Widget _verticalSpacing(double height) => SizedBox(height: height);
}
