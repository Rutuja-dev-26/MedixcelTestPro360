/// success : true
/// data : [{"iStageID":"4","sStageName":"Test Completed in Machine"},{"iStageID":"12","sStageName":"Test Cancelled"},{"iStageID":"13","sStageName":"Test Rejected"},{"iStageID":"14","sStageName":"Test Code Updated"}]

class WorkflowStageDropdown {
  WorkflowStageDropdown({
      bool? success, 
      List<Data>? data,}){
    _success = success;
    _data = data;
}

  WorkflowStageDropdown.fromJson(dynamic json) {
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
WorkflowStageDropdown copyWith({  bool? success,
  List<Data>? data,
}) => WorkflowStageDropdown(  success: success ?? _success,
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

/// iStageID : "4"
/// sStageName : "Test Completed in Machine"

class Data {
  Data({
      String? iStageID, 
      String? sStageName,}){
    _iStageID = iStageID;
    _sStageName = sStageName;
}

  Data.fromJson(dynamic json) {
    _iStageID = json['iStageID'];
    _sStageName = json['sStageName'];
  }
  String? _iStageID;
  String? _sStageName;
Data copyWith({  String? iStageID,
  String? sStageName,
}) => Data(  iStageID: iStageID ?? _iStageID,
  sStageName: sStageName ?? _sStageName,
);
  String? get iStageID => _iStageID;
  String? get sStageName => _sStageName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iStageID'] = _iStageID;
    map['sStageName'] = _sStageName;
    return map;
  }

}