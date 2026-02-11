/// success : true
/// data : [{"iStaffID":"24","iUserID":"24","iUserTypeID":"12","sUserType":"Phlebotomist","sName":"Amey Damle","sMobile":"9926134428","sEmail":"amey.damle@Plus91.in","sGender":"Male","sDob":"2019-04-02"}]
/// recordsTotal : 1

class PhlebotomistList {
  PhlebotomistList({
      bool? success, 
      List<DataPhlebotomist>? data,
      num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
}

  PhlebotomistList.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataPhlebotomist.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<DataPhlebotomist>? _data;
  num? _recordsTotal;
PhlebotomistList copyWith({  bool? success,
  List<DataPhlebotomist>? data,
  num? recordsTotal,
}) => PhlebotomistList(  success: success ?? _success,
  data: data ?? _data,
  recordsTotal: recordsTotal ?? _recordsTotal,
);
  bool? get success => _success;
  List<DataPhlebotomist>? get data => _data;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }

}

/// iStaffID : "24"
/// iUserID : "24"
/// iUserTypeID : "12"
/// sUserType : "Phlebotomist"
/// sName : "Amey Damle"
/// sMobile : "9926134428"
/// sEmail : "amey.damle@Plus91.in"
/// sGender : "Male"
/// sDob : "2019-04-02"

class DataPhlebotomist {
  DataPhlebotomist({
      String? iStaffID, 
      String? iUserID, 
      String? iUserTypeID, 
      String? sUserType, 
      String? sName, 
      String? sMobile, 
      String? sEmail, 
      String? sGender, 
      String? sDob,}){
    _iStaffID = iStaffID;
    _iUserID = iUserID;
    _iUserTypeID = iUserTypeID;
    _sUserType = sUserType;
    _sName = sName;
    _sMobile = sMobile;
    _sEmail = sEmail;
    _sGender = sGender;
    _sDob = sDob;
}

  DataPhlebotomist.fromJson(dynamic json) {
    _iStaffID = json['iStaffID'];
    _iUserID = json['iUserID'];
    _iUserTypeID = json['iUserTypeID'];
    _sUserType = json['sUserType'];
    _sName = json['sName'];
    _sMobile = json['sMobile'];
    _sEmail = json['sEmail'];
    _sGender = json['sGender'];
    _sDob = json['sDob'];
  }
  String? _iStaffID;
  String? _iUserID;
  String? _iUserTypeID;
  String? _sUserType;
  String? _sName;
  String? _sMobile;
  String? _sEmail;
  String? _sGender;
  String? _sDob;
  DataPhlebotomist copyWith({  String? iStaffID,
  String? iUserID,
  String? iUserTypeID,
  String? sUserType,
  String? sName,
  String? sMobile,
  String? sEmail,
  String? sGender,
  String? sDob,
}) => DataPhlebotomist(  iStaffID: iStaffID ?? _iStaffID,
  iUserID: iUserID ?? _iUserID,
  iUserTypeID: iUserTypeID ?? _iUserTypeID,
  sUserType: sUserType ?? _sUserType,
  sName: sName ?? _sName,
  sMobile: sMobile ?? _sMobile,
  sEmail: sEmail ?? _sEmail,
  sGender: sGender ?? _sGender,
  sDob: sDob ?? _sDob,
);
  String? get iStaffID => _iStaffID;
  String? get iUserID => _iUserID;
  String? get iUserTypeID => _iUserTypeID;
  String? get sUserType => _sUserType;
  String? get sName => _sName;
  String? get sMobile => _sMobile;
  String? get sEmail => _sEmail;
  String? get sGender => _sGender;
  String? get sDob => _sDob;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iStaffID'] = _iStaffID;
    map['iUserID'] = _iUserID;
    map['iUserTypeID'] = _iUserTypeID;
    map['sUserType'] = _sUserType;
    map['sName'] = _sName;
    map['sMobile'] = _sMobile;
    map['sEmail'] = _sEmail;
    map['sGender'] = _sGender;
    map['sDob'] = _sDob;
    return map;
  }

}