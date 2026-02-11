/// success : true
/// message : "Level 3 verification has been successfully Accepted"
/// current_status : "Report Created"
/// current_status_id : "10"
/// aCurrentStatus : [{"iServiceID":273,"current_status":"Workorder Registration","current_status_id":"1"}]

class SubmitTestVerification {
  SubmitTestVerification({
      bool? success, 
      String? message, 
      String? currentStatus, 
      String? currentStatusId, 
      List<ACurrentStatus>? aCurrentStatus,}){
    _success = success;
    _message = message;
    _currentStatus = currentStatus;
    _currentStatusId = currentStatusId;
    _aCurrentStatus = aCurrentStatus;
}

  SubmitTestVerification.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _currentStatus = json['current_status'];
    _currentStatusId = json['current_status_id'];
    if (json['aCurrentStatus'] != null) {
      _aCurrentStatus = [];
      json['aCurrentStatus'].forEach((v) {
        _aCurrentStatus?.add(ACurrentStatus.fromJson(v));
      });
    }
  }
  bool? _success;
  String? _message;
  String? _currentStatus;
  String? _currentStatusId;
  List<ACurrentStatus>? _aCurrentStatus;
SubmitTestVerification copyWith({  bool? success,
  String? message,
  String? currentStatus,
  String? currentStatusId,
  List<ACurrentStatus>? aCurrentStatus,
}) => SubmitTestVerification(  success: success ?? _success,
  message: message ?? _message,
  currentStatus: currentStatus ?? _currentStatus,
  currentStatusId: currentStatusId ?? _currentStatusId,
  aCurrentStatus: aCurrentStatus ?? _aCurrentStatus,
);
  bool? get success => _success;
  String? get message => _message;
  String? get currentStatus => _currentStatus;
  String? get currentStatusId => _currentStatusId;
  List<ACurrentStatus>? get aCurrentStatus => _aCurrentStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    map['current_status'] = _currentStatus;
    map['current_status_id'] = _currentStatusId;
    if (_aCurrentStatus != null) {
      map['aCurrentStatus'] = _aCurrentStatus?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iServiceID : 273
/// current_status : "Workorder Registration"
/// current_status_id : "1"

class ACurrentStatus {
  ACurrentStatus({
      num? iServiceID, 
      String? currentStatus, 
      String? currentStatusId,}){
    _iServiceID = iServiceID;
    _currentStatus = currentStatus;
    _currentStatusId = currentStatusId;
}

  ACurrentStatus.fromJson(dynamic json) {
    _iServiceID = json['iServiceID'];
    _currentStatus = json['current_status'];
    _currentStatusId = json['current_status_id'];
  }
  num? _iServiceID;
  String? _currentStatus;
  String? _currentStatusId;
ACurrentStatus copyWith({  num? iServiceID,
  String? currentStatus,
  String? currentStatusId,
}) => ACurrentStatus(  iServiceID: iServiceID ?? _iServiceID,
  currentStatus: currentStatus ?? _currentStatus,
  currentStatusId: currentStatusId ?? _currentStatusId,
);
  num? get iServiceID => _iServiceID;
  String? get currentStatus => _currentStatus;
  String? get currentStatusId => _currentStatusId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iServiceID'] = _iServiceID;
    map['current_status'] = _currentStatus;
    map['current_status_id'] = _currentStatusId;
    return map;
  }

}