/// success : true
/// sMessage : "Workorder created successfully."
/// iScheduleID : 460

class WorkorderResponse {
  WorkorderResponse({
      bool? success, 
      String? sMessage, 
      num? iScheduleID,}){
    _success = success;
    _sMessage = sMessage;
    _iScheduleID = iScheduleID;
}

  WorkorderResponse.fromJson(dynamic json) {
    _success = json['success'];
    _sMessage = json['sMessage'];
    _iScheduleID = json['iScheduleID'];
  }
  bool? _success;
  String? _sMessage;
  num? _iScheduleID;
WorkorderResponse copyWith({  bool? success,
  String? sMessage,
  num? iScheduleID,
}) => WorkorderResponse(  success: success ?? _success,
  sMessage: sMessage ?? _sMessage,
  iScheduleID: iScheduleID ?? _iScheduleID,
);
  bool? get success => _success;
  String? get sMessage => _sMessage;
  num? get iScheduleID => _iScheduleID;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['sMessage'] = _sMessage;
    map['iScheduleID'] = _iScheduleID;
    return map;
  }

}