import 'dart:convert';

class ErrorDetail {
  final String code;
  final String message;

  ErrorDetail({required this.code, required this.message});

  factory ErrorDetail.fromJson(Map<String, dynamic> json) {
    return ErrorDetail(
      code: json['code'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

class ErrorDetails {
  final bool error;
  final String exception;
  final String errorAt;
  final int statusCode;
  final String reasonPhrase;
  final String message;

  ErrorDetails({
    required this.error,
    required this.exception,
    required this.errorAt,
    required this.statusCode,
    required this.reasonPhrase,
    required this.message,
  });

  factory ErrorDetails.fromJson(Map<String, dynamic> json) {
    return ErrorDetails(
      error: json['error'] ?? false,
      exception: json['exception'] ?? '',
      errorAt: json['error_at'] ?? '',
      statusCode: json['status_code'] ?? 0,
      reasonPhrase: json['reason_phrase'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

class ErrorResponse {
  final int statusCode;
  final Map<String, ErrorDetail> errorMap;
  final ErrorDetails errorDetails;
  final String requestId;

  ErrorResponse({
    required this.statusCode,
    required this.errorMap,
    required this.errorDetails,
    required this.requestId,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, ErrorDetail> errorMap = {};
    for (var key in json.keys) {
      if (RegExp(r'^\d+$').hasMatch(key)) {
        errorMap[key] = ErrorDetail.fromJson(json[key]);
      }
    }

    return ErrorResponse(
      statusCode: json['status_code'] ?? 0,
      errorMap: errorMap,
      errorDetails: ErrorDetails.fromJson(json['error_details'] ?? {}),
      requestId: json['request-id'] ?? '',
    );
  }
}
