/// code : "MIS-400"
/// details : [{"code":"MIS-1041","attribute":{"value":null,"key":null},"message":"You've reached the maximum generate/re-send/verify attempts. Exit your browser and try again."}]
/// message : "Request is invalid. Please enter the correct data."
/// status_code : 400
/// error_details : {"error":true,"exception":"Client error: `POST https://apis.abdm.gov.in/hiecm/cm/v1/apps/generate/otp` resulted in a `400 Bad Request` response:\n{\"code\":\"MIS-400\",\"details\":[{\"code\":\"MIS-1041\",\"attribute\":{\"value\":null,\"key\":null},\"message\":\"You've reached the maxi (truncated...)\n","error_at":"abdm","status_code":400,"reason_phrase":"Bad Request","message":"Request is invalid. Please enter the correct data."}

class AbhaErrorResponse {
  AbhaErrorResponse({
      String? code, 
      List<Details>? details, 
      String? message, 
      num? statusCode, 
      ErrorDetails? errorDetails,}){
    _code = code;
    _details = details;
    _message = message;
    _statusCode = statusCode;
    _errorDetails = errorDetails;
}

  AbhaErrorResponse.fromJson(dynamic json) {
    _code = json['code'];
    if (json['details'] != null) {
      _details = [];
      json['details'].forEach((v) {
        _details?.add(Details.fromJson(v));
      });
    }
    _message = json['message'];
    _statusCode = json['status_code'];
    _errorDetails = json['error_details'] != null ? ErrorDetails.fromJson(json['error_details']) : null;
  }
  String? _code;
  List<Details>? _details;
  String? _message;
  num? _statusCode;
  ErrorDetails? _errorDetails;
AbhaErrorResponse copyWith({  String? code,
  List<Details>? details,
  String? message,
  num? statusCode,
  ErrorDetails? errorDetails,
}) => AbhaErrorResponse(  code: code ?? _code,
  details: details ?? _details,
  message: message ?? _message,
  statusCode: statusCode ?? _statusCode,
  errorDetails: errorDetails ?? _errorDetails,
);
  String? get code => _code;
  List<Details>? get details => _details;
  String? get message => _message;
  num? get statusCode => _statusCode;
  ErrorDetails? get errorDetails => _errorDetails;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    if (_details != null) {
      map['details'] = _details?.map((v) => v.toJson()).toList();
    }
    map['message'] = _message;
    map['status_code'] = _statusCode;
    if (_errorDetails != null) {
      map['error_details'] = _errorDetails?.toJson();
    }
    return map;
  }

}

/// error : true
/// exception : "Client error: `POST https://apis.abdm.gov.in/hiecm/cm/v1/apps/generate/otp` resulted in a `400 Bad Request` response:\n{\"code\":\"MIS-400\",\"details\":[{\"code\":\"MIS-1041\",\"attribute\":{\"value\":null,\"key\":null},\"message\":\"You've reached the maxi (truncated...)\n"
/// error_at : "abdm"
/// status_code : 400
/// reason_phrase : "Bad Request"
/// message : "Request is invalid. Please enter the correct data."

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

/// code : "MIS-1041"
/// attribute : {"value":null,"key":null}
/// message : "You've reached the maximum generate/re-send/verify attempts. Exit your browser and try again."

class Details {
  Details({
      String? code, 
      Attribute? attribute, 
      String? message,}){
    _code = code;
    _attribute = attribute;
    _message = message;
}

  Details.fromJson(dynamic json) {
    _code = json['code'];
    _attribute = json['attribute'] != null ? Attribute.fromJson(json['attribute']) : null;
    _message = json['message'];
  }
  String? _code;
  Attribute? _attribute;
  String? _message;
Details copyWith({  String? code,
  Attribute? attribute,
  String? message,
}) => Details(  code: code ?? _code,
  attribute: attribute ?? _attribute,
  message: message ?? _message,
);
  String? get code => _code;
  Attribute? get attribute => _attribute;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    if (_attribute != null) {
      map['attribute'] = _attribute?.toJson();
    }
    map['message'] = _message;
    return map;
  }

}

/// value : null
/// key : null

class Attribute {
  Attribute({
      dynamic value, 
      dynamic key,}){
    _value = value;
    _key = key;
}

  Attribute.fromJson(dynamic json) {
    _value = json['value'];
    _key = json['key'];
  }
  dynamic _value;
  dynamic _key;
Attribute copyWith({  dynamic value,
  dynamic key,
}) => Attribute(  value: value ?? _value,
  key: key ?? _key,
);
  dynamic get value => _value;
  dynamic get key => _key;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['value'] = _value;
    map['key'] = _key;
    return map;
  }

}