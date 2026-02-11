/// sToken : "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI1QzM3cnVudkNKaTY4d2pHcW5QN0lDIiwiaWF0IjoxNzMwODA5OTEzLCJuYmYiOjE3MzA4MDk5MTMsImV4cCI6MTczMDgxMzUxMywic0NsaWVudEtleSI6IlFPWllDYnB6RmYiLCJpVXNlcklkIjoiMTYiLCJ0eXBlIjoiYWNjZXNzX3Rva2VuIiwidG9rZW5faWQiOjQ1MzY1M30.JmAC8575lHGgshAyAys1-h1y3SL0VTuNzBbId85wTgQ"
/// sRefreshToken : "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJMUlQyMTNWYnVqWGdYZVBEd3VuWk0iLCJpYXQiOjE3MzA4MDk5MTMsIm5iZiI6MTczMDgwOTkxMywiZXhwIjoxNzMzNDAxOTEzLCJzQ2xpZW50S2V5IjoiUU9aWUNicHpGZiIsImlVc2VySWQiOiIxNiIsInR5cGUiOiJyZWZyZXNoX3Rva2VuIiwidG9rZW5faWQiOjQ1MzY1NH0.x3lQvnCnyVsJhrx_fR1HgeXUPMhOSUowrWFjIRI1xDQ"
/// sMessage : "Success"
/// iUserId : "16"
/// iStaffId : "16"
/// iUserTypeId : "6"
/// sUserType : "Lab Manager"

class LoginUser {
  LoginUser({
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

  LoginUser.fromJson(dynamic json) {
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
LoginUser copyWith({  String? sToken,
  String? sRefreshToken,
  String? sMessage,
  String? iUserId,
  String? iStaffId,
  String? iUserTypeId,
  String? sUserType,
}) => LoginUser(  sToken: sToken ?? _sToken,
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