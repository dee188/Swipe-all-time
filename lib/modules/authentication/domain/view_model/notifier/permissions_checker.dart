import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'ui_handler.dart';
import 'ui_handler_impl.dart';

/// Enum representing different app permissions.
enum PermissionType { location, notification }

/// Provider for PermissionCheckerNotifier.
final permissionCheckerProvider =
    StateNotifierProvider<PermissionCheckerNotifier, Map<PermissionType, bool>>(
        (ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return PermissionCheckerNotifier(uiHandler);
});

/// Handles checking and tracking permission states.
class PermissionCheckerNotifier
    extends StateNotifier<Map<PermissionType, bool>> {
  final UIHandler _uiHandler;

  PermissionCheckerNotifier(this._uiHandler)
      : super({
          PermissionType.location: false,
          PermissionType.notification: false,
        });

  /// ✅ Checks and updates multiple permissions safely.
  Future<void> checkPermissions(List<PermissionType> permissions) async {
    LoggerService.logInfo("🔍 Checking permissions: $permissions");

    final updatedState = Map<PermissionType, bool>.from(state);

    for (final permission in permissions) {
      try {
        final granted = await _checkSinglePermission(permission);
        updatedState[permission] = granted;
        LoggerService.logInfo("✅ Permission ${permission.name}: $granted");
      } catch (e, s) {
        LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'Failed to check permission: ${permission.name}',
        );
        updatedState[permission] = false; // mark failed checks as false
      }
    }

    // ✅ Only update state if it changed
    if (!_mapEquals(state, updatedState)) {
      state = updatedState;
      LoggerService.logInfo("🔄 Permission state updated: $state");
    }
  }

  /// ✅ Check a single permission safely.
  Future<bool> _checkSinglePermission(PermissionType permission) async {
    switch (permission) {
      case PermissionType.notification:
        return _uiHandler.isNotificationPermissionGranted();
      case PermissionType.location:
        return _uiHandler.isLocationPermissionGranted();
    }
  }

  /// ✅ Reset all permissions to false.
  void resetPermissions() {
    state = {
      for (var key in PermissionType.values) key: false,
    };
    LoggerService.logInfo("🧹 All permissions reset to false.");
  }

  /// Utility: compares two maps deeply.
  bool _mapEquals(Map a, Map b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/cores/others/logger_service.dart';

// import 'ui_handler.dart';
// import 'ui_handler_impl.dart';

// /// Enum for better type safety when managing permissions.
// enum Permission { location, notification }

// final permissionCheckerProvider =
//     StateNotifierProvider<PermissionCheckerNotifier, Map<Permission, bool>>((
//   ref,
// ) {
//   final UIHandler uiHandler = ref.read(authenticationUIHandlerProvider);
//   return PermissionCheckerNotifier(uiHandler);
// });

// /// StateNotifier class to manage permission states.
// class PermissionCheckerNotifier extends StateNotifier<Map<Permission, bool>> {
//   final UIHandler uiHandler;

//   /// Constructor to initialize the default state.
//   PermissionCheckerNotifier(this.uiHandler)
//       : super({
//           Permission.location: false,
//           Permission.notification: false,
//         });

//   /// Method to check and update the state of specified permissions.
//   Future<void> checkPermissions(List<Permission> permissions) async {
//     log.d("You called the permission checker 1::::");
//     try {
//       final updatedState = Map<Permission, bool>.from(state);
//       log.d("You called the permission checker 2::::");
//       for (final permission in permissions) {
//         log.d("You called the permission checker 3::::");
//         switch (permission) {
//           case Permission.notification:
//             log.d("You called the permission checker 4::::");
//             updatedState[Permission.notification] =
//                 await uiHandler.isNotificationPermissionGranted();
//             break;
//           case Permission.location:
//             log.d("You called the permission checker 5::::");
//             updatedState[Permission.location] =
//                 await uiHandler.isLocationPermissionGranted();
//             break;
//         }
//       }
//       log.d("You called the permission checker 6::::");
//       state = updatedState;
//     } catch (e) {
//       log.d("You called the permission checker 7::::$e");
//       // Handle any errors (optional: log or notify the user)
//       state = state.map((key, value) => MapEntry(key, false));
//     }
//   }
// }
