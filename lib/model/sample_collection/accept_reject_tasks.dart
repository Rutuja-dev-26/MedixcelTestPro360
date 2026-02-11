/// success : true
/// message : "staff seven Phlebotomist accepted sample collection request for schedule_id : 580"

class AcceptRejectTasks {
  AcceptRejectTasks({
      bool? success, 
      String? message,}){
    _success = success;
    _message = message;
}

  AcceptRejectTasks.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
  }
  bool? _success;
  String? _message;
AcceptRejectTasks copyWith({  bool? success,
  String? message,
}) => AcceptRejectTasks(  success: success ?? _success,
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