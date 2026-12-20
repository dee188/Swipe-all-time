class ResponseModel<T> {
  late int? statusCode;
  late ErrorModel? error;
  late bool valid = false;
  late String? message = '';
  late String token;
  late T? data;

  ResponseModel({
    bool? valid,
    String? message,
    int? statusCode,
    this.data,
    ErrorModel? error,
    String? token,
  }) {
    this.valid = valid ?? false;
    this.message = message ?? '';
    this.statusCode = statusCode ?? 000;
    this.token = token ?? '';
    this.error = error ?? ErrorModel();
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "valid": valid,
        "message": message,
        "token": token,
        "data": data,
        "error": error?.toJson(),
      };

  // Optional generic fromJson method skeleton (requires T deserializer)
  factory ResponseModel.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic)? fromDataJson,
  }) {
    return ResponseModel<T>(
      statusCode: json['statusCode'],
      valid: json['valid'] ?? false,
      message: json['message'],
      token: json['token'],
      error: json['error'] != null ? ErrorModel.fromJson(json['error']) : null,
      data: fromDataJson != null && json['data'] != null
          ? fromDataJson(json['data'])
          : null,
    );
  }
}

class ErrorModel {
  final String? errorCode;
  final String? message;
  final dynamic errorField;
  final String? token;

  ErrorModel({
    this.errorCode,
    this.message,
    this.errorField,
    this.token,
  });

  Map<String, dynamic> toJson() => {
        "errorCode": errorCode,
        "message": message,
        "errorField": errorField,
        "token": token,
      };

  factory ErrorModel.fromJson(Map<String, dynamic> json) {
    return ErrorModel(
      errorCode: json['errorCode'] as String?,
      message: json['message'] as String? ?? json['error'] as String?,
      errorField: json['errorField'],
      token: json['token'] as String?,
    );
  }
}
