/// success : true
/// code : 200
/// message : "Tests under the profile were cancelled successfully."

class CancelProfileTestResponse {
  CancelProfileTestResponse({
      bool? success, 
      num? code, 
      String? message,}){
    _success = success;
    _code = code;
    _message = message;
}

  CancelProfileTestResponse.fromJson(dynamic json) {
    _success = json['success'];
    _code = json['code'];
    _message = json['message'];
  }
  bool? _success;
  num? _code;
  String? _message;
CancelProfileTestResponse copyWith({  bool? success,
  num? code,
  String? message,
}) => CancelProfileTestResponse(  success: success ?? _success,
  code: code ?? _code,
  message: message ?? _message,
);
  bool? get success => _success;
  num? get code => _code;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['code'] = _code;
    map['message'] = _message;
    return map;
  }

}