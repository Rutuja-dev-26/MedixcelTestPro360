/// success : true
/// data : [{"iServiceID":273,"iScheduleId":31061,"current_status":"Report Created","current_status_id":"10","message":"Level 1 and Level 2 verifications have been successfully accepted"},{"iServiceID":274,"iScheduleId":31061,"current_status":"Report Created","current_status_id":"10","message":"Level 1 and Level 2 verifications have been successfully accepted"}]

class BulkTestVerification {
  BulkTestVerification({
      bool? success, 
      List<Data>? data,}){
    _success = success;
    _data = data;
}

  BulkTestVerification.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Data.fromJson(v));
      });
    }
  }
  bool? _success;
  List<Data>? _data;
BulkTestVerification copyWith({  bool? success,
  List<Data>? data,
}) => BulkTestVerification(  success: success ?? _success,
  data: data ?? _data,
);
  bool? get success => _success;
  List<Data>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iServiceID : 273
/// iScheduleId : 31061
/// current_status : "Report Created"
/// current_status_id : "10"
/// message : "Level 1 and Level 2 verifications have been successfully accepted"

class Data {
  Data({
      num? iServiceID, 
      num? iScheduleId, 
      String? currentStatus, 
      String? currentStatusId, 
      String? message,}){
    _iServiceID = iServiceID;
    _iScheduleId = iScheduleId;
    _currentStatus = currentStatus;
    _currentStatusId = currentStatusId;
    _message = message;
}

  Data.fromJson(dynamic json) {
    _iServiceID = json['iServiceID'];
    _iScheduleId = json['iScheduleId'];
    _currentStatus = json['current_status'];
    _currentStatusId = json['current_status_id'];
    _message = json['message'];
  }
  num? _iServiceID;
  num? _iScheduleId;
  String? _currentStatus;
  String? _currentStatusId;
  String? _message;
Data copyWith({  num? iServiceID,
  num? iScheduleId,
  String? currentStatus,
  String? currentStatusId,
  String? message,
}) => Data(  iServiceID: iServiceID ?? _iServiceID,
  iScheduleId: iScheduleId ?? _iScheduleId,
  currentStatus: currentStatus ?? _currentStatus,
  currentStatusId: currentStatusId ?? _currentStatusId,
  message: message ?? _message,
);
  num? get iServiceID => _iServiceID;
  num? get iScheduleId => _iScheduleId;
  String? get currentStatus => _currentStatus;
  String? get currentStatusId => _currentStatusId;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iServiceID'] = _iServiceID;
    map['iScheduleId'] = _iScheduleId;
    map['current_status'] = _currentStatus;
    map['current_status_id'] = _currentStatusId;
    map['message'] = _message;
    return map;
  }

}