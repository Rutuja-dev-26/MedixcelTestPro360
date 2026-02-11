/// success : true
/// message : "ABHA ID mayankabha1995@abdm already attached to Mayank \nBhatt (P10000176)"
/// oPatient : {"sPatientNo":"P10000176","sPatientName":"Mayank Bhatt","sPatientFirstName":"Mayank","sPatientMiddleName":"","sPatientLastName":"Bhatt","sGender":"Male"}
/// bIsLinked : true

class CheckAbhaAlreadyLink {
  CheckAbhaAlreadyLink({
      bool? success, 
      String? message, 
      OPatient? oPatient, 
      bool? bIsLinked,}){
    _success = success;
    _message = message;
    _oPatient = oPatient;
    _bIsLinked = bIsLinked;
}

  CheckAbhaAlreadyLink.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _oPatient = json['oPatient'] != null ? OPatient.fromJson(json['oPatient']) : null;
    _bIsLinked = json['bIsLinked'];
  }
  bool? _success;
  String? _message;
  OPatient? _oPatient;
  bool? _bIsLinked;
CheckAbhaAlreadyLink copyWith({  bool? success,
  String? message,
  OPatient? oPatient,
  bool? bIsLinked,
}) => CheckAbhaAlreadyLink(  success: success ?? _success,
  message: message ?? _message,
  oPatient: oPatient ?? _oPatient,
  bIsLinked: bIsLinked ?? _bIsLinked,
);
  bool? get success => _success;
  String? get message => _message;
  OPatient? get oPatient => _oPatient;
  bool? get bIsLinked => _bIsLinked;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    if (_oPatient != null) {
      map['oPatient'] = _oPatient?.toJson();
    }
    map['bIsLinked'] = _bIsLinked;
    return map;
  }

}

/// sPatientNo : "P10000176"
/// sPatientName : "Mayank Bhatt"
/// sPatientFirstName : "Mayank"
/// sPatientMiddleName : ""
/// sPatientLastName : "Bhatt"
/// sGender : "Male"

class OPatient {
  OPatient({
      String? sPatientNo, 
      String? sPatientName, 
      String? sPatientFirstName, 
      String? sPatientMiddleName, 
      String? sPatientLastName, 
      String? sGender,}){
    _sPatientNo = sPatientNo;
    _sPatientName = sPatientName;
    _sPatientFirstName = sPatientFirstName;
    _sPatientMiddleName = sPatientMiddleName;
    _sPatientLastName = sPatientLastName;
    _sGender = sGender;
}

  OPatient.fromJson(dynamic json) {
    _sPatientNo = json['sPatientNo'];
    _sPatientName = json['sPatientName'];
    _sPatientFirstName = json['sPatientFirstName'];
    _sPatientMiddleName = json['sPatientMiddleName'];
    _sPatientLastName = json['sPatientLastName'];
    _sGender = json['sGender'];
  }
  String? _sPatientNo;
  String? _sPatientName;
  String? _sPatientFirstName;
  String? _sPatientMiddleName;
  String? _sPatientLastName;
  String? _sGender;
OPatient copyWith({  String? sPatientNo,
  String? sPatientName,
  String? sPatientFirstName,
  String? sPatientMiddleName,
  String? sPatientLastName,
  String? sGender,
}) => OPatient(  sPatientNo: sPatientNo ?? _sPatientNo,
  sPatientName: sPatientName ?? _sPatientName,
  sPatientFirstName: sPatientFirstName ?? _sPatientFirstName,
  sPatientMiddleName: sPatientMiddleName ?? _sPatientMiddleName,
  sPatientLastName: sPatientLastName ?? _sPatientLastName,
  sGender: sGender ?? _sGender,
);
  String? get sPatientNo => _sPatientNo;
  String? get sPatientName => _sPatientName;
  String? get sPatientFirstName => _sPatientFirstName;
  String? get sPatientMiddleName => _sPatientMiddleName;
  String? get sPatientLastName => _sPatientLastName;
  String? get sGender => _sGender;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sPatientNo'] = _sPatientNo;
    map['sPatientName'] = _sPatientName;
    map['sPatientFirstName'] = _sPatientFirstName;
    map['sPatientMiddleName'] = _sPatientMiddleName;
    map['sPatientLastName'] = _sPatientLastName;
    map['sGender'] = _sGender;
    return map;
  }

}