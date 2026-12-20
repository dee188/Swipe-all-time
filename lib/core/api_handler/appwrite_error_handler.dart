import 'package:appwrite/appwrite.dart';
import 'package:swipe/cores/others/logger_service.dart';

class AppwriteErrorHandler {
  static String parse(dynamic error) {
    if (error is AppwriteException) {
      return _mapAppwriteError(error);
    }
    return "Unexpected error occurred";
  }

  static String _mapAppwriteError(AppwriteException e) {
    final code = e.code;
    final message = e.message ?? "Unknown Appwrite error";

    LoggerService.logError(
      error: e,
      reason: "AppwriteException",
      errorCode: "APPWRITE_$code",
    );

    switch (code) {
      case 0:
        return "Could not connect to server. Check internet connection.";
      case 400:
        return "Invalid request sent to the server.";
      case 401:
        return "Your session expired. Please login again.";
      case 403:
        return "You do not have permission to access this resource.";
      case 404:
        return "The requested resource was not found.";
      case 409:
        if ((message.toLowerCase().contains('exist') ||
            message.toLowerCase().contains('already'))) {
          return "An account with this email already exists. Please log in instead.";
        }
        return "Conflict error: $message";
      case 500:
        return "Internal server error. Try again later.";
      case 503:
        return "Server is temporarily unavailable. Try later.";
      default:
        return message;
    }
  }
}
