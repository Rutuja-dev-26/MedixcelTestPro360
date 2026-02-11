
class ApiResponse {
  final ErrorDetails errorDetails;
  final String requestId;
  final String status;
  final int statusCode;

  ApiResponse({
    required this.errorDetails,
    required this.requestId,
    required this.status,
    required this.statusCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      errorDetails: ErrorDetails.fromJson(json['error_details']),
      requestId: json['requestId'],
      status: json['status'],
      statusCode: json['status_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'error_details': errorDetails.toJson(),
      'requestId': requestId,
      'status': status,
      'status_code': statusCode,
    };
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
      error: json['error'],
      exception: json['exception'],
      errorAt: json['error_at'],
      statusCode: json['status_code'],
      reasonPhrase: json['reason_phrase'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'error': error,
      'exception': exception,
      'error_at': errorAt,
      'status_code': statusCode,
      'reason_phrase': reasonPhrase,
      'message': message,
    };
  }
}

class Error {
  final String code;
  final String message;

  Error({
    required this.code,
    required this.message,
  });

  factory Error.fromJson(Map<String, dynamic> json) {
    return Error(
      code: json['code'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
    };
  }
}