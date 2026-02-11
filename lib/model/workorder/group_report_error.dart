/// error : true
/// error_code : 400
/// message : "Group report not available as only one test present in this workorder."

class GroupReportError {
  GroupReportError({
      bool? error, 
      num? errorCode, 
      String? message,}){
    _error = error;
    _errorCode = errorCode;
    _message = message;
}

  GroupReportError.fromJson(dynamic json) {
    _error = json['error'];
    _errorCode = json['error_code'];
    _message = json['message'];
  }
  bool? _error;
  num? _errorCode;
  String? _message;
GroupReportError copyWith({  bool? error,
  num? errorCode,
  String? message,
}) => GroupReportError(  error: error ?? _error,
  errorCode: errorCode ?? _errorCode,
  message: message ?? _message,
);
  bool? get error => _error;
  num? get errorCode => _errorCode;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['error'] = _error;
    map['error_code'] = _errorCode;
    map['message'] = _message;
    return map;
  }

}