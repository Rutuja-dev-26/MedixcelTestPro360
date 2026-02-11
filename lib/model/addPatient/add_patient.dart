/// sCode : 200
/// sMessage : "Patient added successfully"
/// iPatientId : 130
/// sPatientNo : "P10000058"

class AddPatient {
  AddPatient({
      num? sCode, 
      String? sMessage, 
      num? iPatientId, 
      String? sPatientNo,}){
    _sCode = sCode;
    _sMessage = sMessage;
    _iPatientId = iPatientId;
    _sPatientNo = sPatientNo;
}

  AddPatient.fromJson(dynamic json) {
    _sCode = json['sCode'];
    _sMessage = json['sMessage'];
    _iPatientId = json['iPatientId'];
    _sPatientNo = json['sPatientNo'];
  }
  num? _sCode;
  String? _sMessage;
  num? _iPatientId;
  String? _sPatientNo;
AddPatient copyWith({  num? sCode,
  String? sMessage,
  num? iPatientId,
  String? sPatientNo,
}) => AddPatient(  sCode: sCode ?? _sCode,
  sMessage: sMessage ?? _sMessage,
  iPatientId: iPatientId ?? _iPatientId,
  sPatientNo: sPatientNo ?? _sPatientNo,
);
  num? get sCode => _sCode;
  String? get sMessage => _sMessage;
  num? get iPatientId => _iPatientId;
  String? get sPatientNo => _sPatientNo;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sCode'] = _sCode;
    map['sMessage'] = _sMessage;
    map['iPatientId'] = _iPatientId;
    map['sPatientNo'] = _sPatientNo;
    return map;
  }

}