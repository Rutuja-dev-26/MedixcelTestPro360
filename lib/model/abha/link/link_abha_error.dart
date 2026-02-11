/// code : "ABDM-1211"
/// message : "User not found."
/// status_code : 400
/// error_details : {"error":true,"exception":"Client error: `POST https://abhasbx.abdm.gov.in/abha/api/v3/phr/web/login/abha/search` resulted in a `400 Bad Request` response:\n{\"code\":\"ABDM-1211\",\"message\":\"User not found.\"}\n","error_at":"abdm","status_code":400,"reason_phrase":"Bad Request","message":"User not found."}
/// request-id : "9dd7c5c8-6a1f-485c-a14a-cc5539e6c233"

class LinkAbhaError {
  LinkAbhaError({
      String? code, 
      String? message, 
      num? statusCode, 
      ErrorDetails? errorDetails, 
      String? requestid,}){
    _code = code;
    _message = message;
    _statusCode = statusCode;
    _errorDetails = errorDetails;
    _requestid = requestid;
}

  LinkAbhaError.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _statusCode = json['status_code'];
    _errorDetails = json['error_details'] != null ? ErrorDetails.fromJson(json['error_details']) : null;
    _requestid = json['request-id'];
  }
  String? _code;
  String? _message;
  num? _statusCode;
  ErrorDetails? _errorDetails;
  String? _requestid;
LinkAbhaError copyWith({  String? code,
  String? message,
  num? statusCode,
  ErrorDetails? errorDetails,
  String? requestid,
}) => LinkAbhaError(  code: code ?? _code,
  message: message ?? _message,
  statusCode: statusCode ?? _statusCode,
  errorDetails: errorDetails ?? _errorDetails,
  requestid: requestid ?? _requestid,
);
  String? get code => _code;
  String? get message => _message;
  num? get statusCode => _statusCode;
  ErrorDetails? get errorDetails => _errorDetails;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    map['status_code'] = _statusCode;
    if (_errorDetails != null) {
      map['error_details'] = _errorDetails?.toJson();
    }
    map['request-id'] = _requestid;
    return map;
  }

}

/// error : true
/// exception : "Client error: `POST https://abhasbx.abdm.gov.in/abha/api/v3/phr/web/login/abha/search` resulted in a `400 Bad Request` response:\n{\"code\":\"ABDM-1211\",\"message\":\"User not found.\"}\n"
/// error_at : "abdm"
/// status_code : 400
/// reason_phrase : "Bad Request"
/// message : "User not found."

class ErrorDetails {
  ErrorDetails({
      bool? error, 
      String? exception, 
      String? errorAt, 
      num? statusCode, 
      String? reasonPhrase, 
      String? message,}){
    _error = error;
    _exception = exception;
    _errorAt = errorAt;
    _statusCode = statusCode;
    _reasonPhrase = reasonPhrase;
    _message = message;
}

  ErrorDetails.fromJson(dynamic json) {
    _error = json['error'];
    _exception = json['exception'];
    _errorAt = json['error_at'];
    _statusCode = json['status_code'];
    _reasonPhrase = json['reason_phrase'];
    _message = json['message'];
  }
  bool? _error;
  String? _exception;
  String? _errorAt;
  num? _statusCode;
  String? _reasonPhrase;
  String? _message;
ErrorDetails copyWith({  bool? error,
  String? exception,
  String? errorAt,
  num? statusCode,
  String? reasonPhrase,
  String? message,
}) => ErrorDetails(  error: error ?? _error,
  exception: exception ?? _exception,
  errorAt: errorAt ?? _errorAt,
  statusCode: statusCode ?? _statusCode,
  reasonPhrase: reasonPhrase ?? _reasonPhrase,
  message: message ?? _message,
);
  bool? get error => _error;
  String? get exception => _exception;
  String? get errorAt => _errorAt;
  num? get statusCode => _statusCode;
  String? get reasonPhrase => _reasonPhrase;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['error'] = _error;
    map['exception'] = _exception;
    map['error_at'] = _errorAt;
    map['status_code'] = _statusCode;
    map['reason_phrase'] = _reasonPhrase;
    map['message'] = _message;
    return map;
  }

}