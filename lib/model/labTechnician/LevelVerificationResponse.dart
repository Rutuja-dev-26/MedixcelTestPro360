/// success : true
/// message : "Level 2 verification has been successfully accepted"
/// current_status : "Report Created"
/// current_status_id : "10"

class LevelVerificationResponse {
  LevelVerificationResponse({
      bool? success, 
      String? message, 
      String? currentStatus, 
      String? currentStatusId,}){
    _success = success;
    _message = message;
    _currentStatus = currentStatus;
    _currentStatusId = currentStatusId;
}

  LevelVerificationResponse.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _currentStatus = json['current_status'];
    _currentStatusId = json['current_status_id'];
  }
  bool? _success;
  String? _message;
  String? _currentStatus;
  String? _currentStatusId;
LevelVerificationResponse copyWith({  bool? success,
  String? message,
  String? currentStatus,
  String? currentStatusId,
}) => LevelVerificationResponse(  success: success ?? _success,
  message: message ?? _message,
  currentStatus: currentStatus ?? _currentStatus,
  currentStatusId: currentStatusId ?? _currentStatusId,
);
  bool? get success => _success;
  String? get message => _message;
  String? get currentStatus => _currentStatus;
  String? get currentStatusId => _currentStatusId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    map['current_status'] = _currentStatus;
    map['current_status_id'] = _currentStatusId;
    return map;
  }

}