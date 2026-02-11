/// success : true
/// code : 200
/// message : "Tests under the profile has been marked as ready for verification"
/// aCurrentStatus : [{"iServiceID":273,"current_status":"Test Completed in Machine","current_status_id":"4"},{"iServiceID":275,"current_status":"Test Completed in Machine","current_status_id":"4"}]

class ProfileRfvResponse {
  ProfileRfvResponse({
      bool? success, 
      num? code, 
      String? message, 
      List<ACurrentStatus>? aCurrentStatus,}){
    _success = success;
    _code = code;
    _message = message;
    _aCurrentStatus = aCurrentStatus;
}

  ProfileRfvResponse.fromJson(dynamic json) {
    _success = json['success'];
    _code = json['code'];
    _message = json['message'];
    if (json['aCurrentStatus'] != null) {
      _aCurrentStatus = [];
      json['aCurrentStatus'].forEach((v) {
        _aCurrentStatus?.add(ACurrentStatus.fromJson(v));
      });
    }
  }
  bool? _success;
  num? _code;
  String? _message;
  List<ACurrentStatus>? _aCurrentStatus;
ProfileRfvResponse copyWith({  bool? success,
  num? code,
  String? message,
  List<ACurrentStatus>? aCurrentStatus,
}) => ProfileRfvResponse(  success: success ?? _success,
  code: code ?? _code,
  message: message ?? _message,
  aCurrentStatus: aCurrentStatus ?? _aCurrentStatus,
);
  bool? get success => _success;
  num? get code => _code;
  String? get message => _message;
  List<ACurrentStatus>? get aCurrentStatus => _aCurrentStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['code'] = _code;
    map['message'] = _message;
    if (_aCurrentStatus != null) {
      map['aCurrentStatus'] = _aCurrentStatus?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iServiceID : 273
/// current_status : "Test Completed in Machine"
/// current_status_id : "4"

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