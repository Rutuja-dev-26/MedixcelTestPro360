/// success : true
/// message : "Sample collection request for schedule_id : 581 has been assigned to Amey Damle"

class PhlebotomistsAssignTaskResponse {
  PhlebotomistsAssignTaskResponse({
      bool? success, 
      String? message,}){
    _success = success;
    _message = message;
}

  PhlebotomistsAssignTaskResponse.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
  }
  bool? _success;
  String? _message;
PhlebotomistsAssignTaskResponse copyWith({  bool? success,
  String? message,
}) => PhlebotomistsAssignTaskResponse(  success: success ?? _success,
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