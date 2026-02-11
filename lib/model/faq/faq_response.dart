/// success : true
/// message : "Your helpdesk query has been submitted."

class FaqResponse {
  FaqResponse({
      bool? success, 
      String? message,}){
    _success = success;
    _message = message;
}

  FaqResponse.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
  }
  bool? _success;
  String? _message;
FaqResponse copyWith({  bool? success,
  String? message,
}) => FaqResponse(  success: success ?? _success,
  message: message ?? _message,
);
  bool? get success => _success;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    return map;
  }

}