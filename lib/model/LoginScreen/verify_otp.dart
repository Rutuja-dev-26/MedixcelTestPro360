/// sToken : "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzTFBUU0NXeEdZSXdsSkdzVFk5VXl0IiwiaWF0IjoxNzI5NDExNTQzLCJuYmYiOjE3Mjk0MTE1NDMsImV4cCI6MTcyOTQxNTE0Mywic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMjMifQ.dOe-Hb01apxMkTouZYMhas-svWxdSznR_e7soPa42U0"
/// sRefreshToken : "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxNHFSZlJRYU51UjBhU1VSM1dGQ1h6IiwiaWF0IjoxNzMwNzg0NzU3LCJuYmYiOjE3MzA3ODQ3NTcsImV4cCI6MTczMzM3Njc1Nywic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMjMiLCJ0eXBlIjoicmVmcmVzaF90b2tlbiIsInRva2VuX2lkIjo0MzV9.UxsyF2kJs0iGajpnPceRh6faomP47J0Pld7c7-sv_74"
/// sMessage : "Success"
/// iUserId : "23"
/// iStaffId : "23"
/// iUserTypeId : "6"
/// sUserType : "Lab Manager"

class VerifyOtp {
  VerifyOtp({
      String? sToken, 
      String? sRefreshToken, 
      String? sMessage, 
      String? iUserId, 
      String? iStaffId, 
      String? iUserTypeId, 
      String? sUserType,}){
    _sToken = sToken;
    _sRefreshToken = sRefreshToken;
    _sMessage = sMessage;
    _iUserId = iUserId;
    _iStaffId = iStaffId;
    _iUserTypeId = iUserTypeId;
    _sUserType = sUserType;
}

  VerifyOtp.fromJson(dynamic json) {
    _sToken = json['sToken'];
    _sRefreshToken = json['sRefreshToken'];
    _sMessage = json['sMessage'];
    _iUserId = json['iUserId'];
    _iStaffId = json['iStaffId'];
    _iUserTypeId = json['iUserTypeId'];
    _sUserType = json['sUserType'];
  }
  String? _sToken;
  String? _sRefreshToken;
  String? _sMessage;
  String? _iUserId;
  String? _iStaffId;
  String? _iUserTypeId;
  String? _sUserType;
VerifyOtp copyWith({  String? sToken,
  String? sRefreshToken,
  String? sMessage,
  String? iUserId,
  String? iStaffId,
  String? iUserTypeId,
  String? sUserType,
}) => VerifyOtp(  sToken: sToken ?? _sToken,
  sRefreshToken: sRefreshToken ?? _sRefreshToken,
  sMessage: sMessage ?? _sMessage,
  iUserId: iUserId ?? _iUserId,
  iStaffId: iStaffId ?? _iStaffId,
  iUserTypeId: iUserTypeId ?? _iUserTypeId,
  sUserType: sUserType ?? _sUserType,
);
  String? get sToken => _sToken;
  String? get sRefreshToken => _sRefreshToken;
  String? get sMessage => _sMessage;
  String? get iUserId => _iUserId;
  String? get iStaffId => _iStaffId;
  String? get iUserTypeId => _iUserTypeId;
  String? get sUserType => _sUserType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sToken'] = _sToken;
    map['sRefreshToken'] = _sRefreshToken;
    map['sMessage'] = _sMessage;
    map['iUserId'] = _iUserId;
    map['iStaffId'] = _iStaffId;
    map['iUserTypeId'] = _iUserTypeId;
    map['sUserType'] = _sUserType;
    return map;
  }

}