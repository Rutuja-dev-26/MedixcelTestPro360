/// success : true
/// current_status : "Report Created"
/// current_status_id : "10"
/// message : "The test verification has been completed automatically"

class ReadyForVerificationClass {
  ReadyForVerificationClass({
    bool? success,
    String? currentStatus,
    String? currentStatusId,
    String? message,}){
    _success = success;
    _currentStatus = currentStatus;
    _currentStatusId = currentStatusId;
    _message = message;
  }

  ReadyForVerificationClass.fromJson(dynamic json) {
    _success = json['success'];
    _currentStatus = json['current_status'];
    _currentStatusId = json['current_status_id'];
    _message = json['message'];
  }
  bool? _success;
  String? _currentStatus;
  String? _currentStatusId;
  String? _message;
  ReadyForVerificationClass copyWith({  bool? success,
    String? currentStatus,
    String? currentStatusId,
    String? message,
  }) => ReadyForVerificationClass(  success: success ?? _success,
    currentStatus: currentStatus ?? _currentStatus,
    currentStatusId: currentStatusId ?? _currentStatusId,
    message: message ?? _message,
  );
  bool? get success => _success;
  String? get currentStatus => _currentStatus;
  String? get currentStatusId => _currentStatusId;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['current_status'] = _currentStatus;
    map['current_status_id'] = _currentStatusId;
    map['message'] = _message;
    return map;
  }

}