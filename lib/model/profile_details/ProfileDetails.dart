/// iUserId : "8"
/// sUserName : "Saina LabManager"
/// sUserType : "Lab Manager"
/// iUserType : "6"
/// sLoginUserName : "sainalabmanager@mailinator.com"
/// sProfilePhotoUrl : ""
/// iIsWellnessProvider : null

class ProfileDetails {
  ProfileDetails({
    String? iUserId,
    String? sUserName,
    String? sUserType,
    String? iUserType,
    String? sLoginUserName,
    String? sProfilePhotoUrl,
    dynamic iIsWellnessProvider,}){
    _iUserId = iUserId;
    _sUserName = sUserName;
    _sUserType = sUserType;
    _iUserType = iUserType;
    _sLoginUserName = sLoginUserName;
    _sProfilePhotoUrl = sProfilePhotoUrl;
    _iIsWellnessProvider = iIsWellnessProvider;
  }

  ProfileDetails.fromJson(dynamic json) {
    _iUserId = json['iUserId'];
    _sUserName = json['sUserName'];
    _sUserType = json['sUserType'];
    _iUserType = json['iUserType'];
    _sLoginUserName = json['sLoginUserName'];
    _sProfilePhotoUrl = json['sProfilePhotoUrl'];
    _iIsWellnessProvider = json['iIsWellnessProvider'];
  }
  String? _iUserId;
  String? _sUserName;
  String? _sUserType;
  String? _iUserType;
  String? _sLoginUserName;
  String? _sProfilePhotoUrl;
  dynamic _iIsWellnessProvider;
  ProfileDetails copyWith({  String? iUserId,
    String? sUserName,
    String? sUserType,
    String? iUserType,
    String? sLoginUserName,
    String? sProfilePhotoUrl,
    dynamic iIsWellnessProvider,
  }) => ProfileDetails(  iUserId: iUserId ?? _iUserId,
    sUserName: sUserName ?? _sUserName,
    sUserType: sUserType ?? _sUserType,
    iUserType: iUserType ?? _iUserType,
    sLoginUserName: sLoginUserName ?? _sLoginUserName,
    sProfilePhotoUrl: sProfilePhotoUrl ?? _sProfilePhotoUrl,
    iIsWellnessProvider: iIsWellnessProvider ?? _iIsWellnessProvider,
  );
  String? get iUserId => _iUserId;
  String? get sUserName => _sUserName;
  String? get sUserType => _sUserType;
  String? get iUserType => _iUserType;
  String? get sLoginUserName => _sLoginUserName;
  String? get sProfilePhotoUrl => _sProfilePhotoUrl;
  dynamic get iIsWellnessProvider => _iIsWellnessProvider;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iUserId'] = _iUserId;
    map['sUserName'] = _sUserName;
    map['sUserType'] = _sUserType;
    map['iUserType'] = _iUserType;
    map['sLoginUserName'] = _sLoginUserName;
    map['sProfilePhotoUrl'] = _sProfilePhotoUrl;
    map['iIsWellnessProvider'] = _iIsWellnessProvider;
    return map;
  }

}