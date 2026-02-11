/// headers : {}
/// original : {"message":"Account created successfully","txnId":"9b1176a8-dcd4-4868-812c-0f22a153993d","tokens":{"token":"","expiresIn":1800,"refreshToken":"","refreshExpiresIn":1296000},"ABHAProfile":{"firstName":"Sayli","middleName":"Bhaskar","lastName":"Thube","dob":"**-**-****","gender":"F","photo":"base64 photo","mobile":null,"email":null,"phrAddress":["91731427845110@sbx"],"address":"Gat No.2971,Flat No.30","districtCode":"490","stateCode":"27","pinCode":"412411","abhaType":"STANDARD","stateName":"MAHARASHTRA","districtName":"PUNE","ABHANumber":"91-7314-2784-5110","abhaStatus":"ACTIVE"},"isNew":true,"status_code":200,"request-id":"c9759f26-74e7-46fe-b363-4deb5e09fa31"}
/// exception : null

class VerifyOtpAadhaarFirstTimeResponse {
  VerifyOtpAadhaarFirstTimeResponse({
      dynamic headers, 
      Original? original, 
      dynamic exception,}){
    _headers = headers;
    _original = original;
    _exception = exception;
}

  VerifyOtpAadhaarFirstTimeResponse.fromJson(dynamic json) {
    _headers = json['headers'];
    _original = json['original'] != null ? Original.fromJson(json['original']) : null;
    _exception = json['exception'];
  }
  dynamic _headers;
  Original? _original;
  dynamic _exception;
VerifyOtpAadhaarFirstTimeResponse copyWith({  dynamic headers,
  Original? original,
  dynamic exception,
}) => VerifyOtpAadhaarFirstTimeResponse(  headers: headers ?? _headers,
  original: original ?? _original,
  exception: exception ?? _exception,
);
  dynamic get headers => _headers;
  Original? get original => _original;
  dynamic get exception => _exception;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['headers'] = _headers;
    if (_original != null) {
      map['original'] = _original?.toJson();
    }
    map['exception'] = _exception;
    return map;
  }

}

/// message : "Account created successfully"
/// txnId : "9b1176a8-dcd4-4868-812c-0f22a153993d"
/// tokens : {"token":"","expiresIn":1800,"refreshToken":"","refreshExpiresIn":1296000}
/// ABHAProfile : {"firstName":"Sayli","middleName":"Bhaskar","lastName":"Thube","dob":"**-**-****","gender":"F","photo":"base64 photo","mobile":null,"email":null,"phrAddress":["91731427845110@sbx"],"address":"Gat No.2971,Flat No.30","districtCode":"490","stateCode":"27","pinCode":"412411","abhaType":"STANDARD","stateName":"MAHARASHTRA","districtName":"PUNE","ABHANumber":"91-7314-2784-5110","abhaStatus":"ACTIVE"}
/// isNew : true
/// status_code : 200
/// request-id : "c9759f26-74e7-46fe-b363-4deb5e09fa31"

class Original {
  Original({
      String? message, 
      String? txnId, 
      Tokens? tokens, 
      AbhaProfile_New? aBHAProfile,
      bool? isNew, 
      num? statusCode, 
      String? requestid,}){
    _message = message;
    _txnId = txnId;
    _tokens = tokens;
    _aBHAProfile = aBHAProfile;
    _isNew = isNew;
    _statusCode = statusCode;
    _requestid = requestid;
}

  Original.fromJson(dynamic json) {
    _message = json['message'];
    _txnId = json['txnId'];
    _tokens = json['tokens'] != null ? Tokens.fromJson(json['tokens']) : null;
    _aBHAProfile = json['ABHAProfile'] != null ? AbhaProfile_New.fromJson(json['ABHAProfile']) : null;
    _isNew = json['isNew'];
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _message;
  String? _txnId;
  Tokens? _tokens;
  AbhaProfile_New? _aBHAProfile;
  bool? _isNew;
  num? _statusCode;
  String? _requestid;
Original copyWith({  String? message,
  String? txnId,
  Tokens? tokens,
  AbhaProfile_New? aBHAProfile,
  bool? isNew,
  num? statusCode,
  String? requestid,
}) => Original(  message: message ?? _message,
  txnId: txnId ?? _txnId,
  tokens: tokens ?? _tokens,
  aBHAProfile: aBHAProfile ?? _aBHAProfile,
  isNew: isNew ?? _isNew,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get message => _message;
  String? get txnId => _txnId;
  Tokens? get tokens => _tokens;
  AbhaProfile_New? get aBHAProfile => _aBHAProfile;
  bool? get isNew => _isNew;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['message'] = _message;
    map['txnId'] = _txnId;
    if (_tokens != null) {
      map['tokens'] = _tokens?.toJson();
    }
    if (_aBHAProfile != null) {
      map['ABHAProfile'] = _aBHAProfile?.toJson();
    }
    map['isNew'] = _isNew;
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}

/// firstName : "Sayli"
/// middleName : "Bhaskar"
/// lastName : "Thube"
/// dob : "**-**-****"
/// gender : "F"
/// photo : "base64 photo"
/// mobile : null
/// email : null
/// phrAddress : ["91731427845110@sbx"]
/// address : "Gat No.2971,Flat No.30"
/// districtCode : "490"
/// stateCode : "27"
/// pinCode : "412411"
/// abhaType : "STANDARD"
/// stateName : "MAHARASHTRA"
/// districtName : "PUNE"
/// ABHANumber : "91-7314-2784-5110"
/// abhaStatus : "ACTIVE"

class AbhaProfile_New {
  AbhaProfile_New({
      String? firstName, 
      String? middleName, 
      String? lastName, 
      String? dob, 
      String? gender, 
      String? photo, 
      dynamic mobile, 
      dynamic email, 
      List<String>? phrAddress, 
      String? address, 
      String? districtCode, 
      String? stateCode, 
      String? pinCode, 
      String? abhaType, 
      String? stateName, 
      String? districtName, 
      String? aBHANumber, 
      String? abhaStatus,}){
    _firstName = firstName;
    _middleName = middleName;
    _lastName = lastName;
    _dob = dob;
    _gender = gender;
    _photo = photo;
    _mobile = mobile;
    _email = email;
    _phrAddress = phrAddress;
    _address = address;
    _districtCode = districtCode;
    _stateCode = stateCode;
    _pinCode = pinCode;
    _abhaType = abhaType;
    _stateName = stateName;
    _districtName = districtName;
    _aBHANumber = aBHANumber;
    _abhaStatus = abhaStatus;
}

  AbhaProfile_New.fromJson(dynamic json) {
    _firstName = json['firstName'];
    _middleName = json['middleName'];
    _lastName = json['lastName'];
    _dob = json['dob'];
    _gender = json['gender'];
    _photo = json['photo'];
    _mobile = json['mobile'];
    _email = json['email'];
    _phrAddress = json['phrAddress'] != null ? json['phrAddress'].cast<String>() : [];
    _address = json['address'];
    _districtCode = json['districtCode'];
    _stateCode = json['stateCode'];
    _pinCode = json['pinCode'];
    _abhaType = json['abhaType'];
    _stateName = json['stateName'];
    _districtName = json['districtName'];
    _aBHANumber = json['ABHANumber'];
    _abhaStatus = json['abhaStatus'];
  }
  String? _firstName;
  String? _middleName;
  String? _lastName;
  String? _dob;
  String? _gender;
  String? _photo;
  dynamic _mobile;
  dynamic _email;
  List<String>? _phrAddress;
  String? _address;
  String? _districtCode;
  String? _stateCode;
  String? _pinCode;
  String? _abhaType;
  String? _stateName;
  String? _districtName;
  String? _aBHANumber;
  String? _abhaStatus;
AbhaProfile_New copyWith({  String? firstName,
  String? middleName,
  String? lastName,
  String? dob,
  String? gender,
  String? photo,
  dynamic mobile,
  dynamic email,
  List<String>? phrAddress,
  String? address,
  String? districtCode,
  String? stateCode,
  String? pinCode,
  String? abhaType,
  String? stateName,
  String? districtName,
  String? aBHANumber,
  String? abhaStatus,
}) => AbhaProfile_New(  firstName: firstName ?? _firstName,
  middleName: middleName ?? _middleName,
  lastName: lastName ?? _lastName,
  dob: dob ?? _dob,
  gender: gender ?? _gender,
  photo: photo ?? _photo,
  mobile: mobile ?? _mobile,
  email: email ?? _email,
  phrAddress: phrAddress ?? _phrAddress,
  address: address ?? _address,
  districtCode: districtCode ?? _districtCode,
  stateCode: stateCode ?? _stateCode,
  pinCode: pinCode ?? _pinCode,
  abhaType: abhaType ?? _abhaType,
  stateName: stateName ?? _stateName,
  districtName: districtName ?? _districtName,
  aBHANumber: aBHANumber ?? _aBHANumber,
  abhaStatus: abhaStatus ?? _abhaStatus,
);
  String? get firstName => _firstName;
  String? get middleName => _middleName;
  String? get lastName => _lastName;
  String? get dob => _dob;
  String? get gender => _gender;
  String? get photo => _photo;
  dynamic get mobile => _mobile;
  dynamic get email => _email;
  List<String>? get phrAddress => _phrAddress;
  String? get address => _address;
  String? get districtCode => _districtCode;
  String? get stateCode => _stateCode;
  String? get pinCode => _pinCode;
  String? get abhaType => _abhaType;
  String? get stateName => _stateName;
  String? get districtName => _districtName;
  String? get aBHANumber => _aBHANumber;
  String? get abhaStatus => _abhaStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['firstName'] = _firstName;
    map['middleName'] = _middleName;
    map['lastName'] = _lastName;
    map['dob'] = _dob;
    map['gender'] = _gender;
    map['photo'] = _photo;
    map['mobile'] = _mobile;
    map['email'] = _email;
    map['phrAddress'] = _phrAddress;
    map['address'] = _address;
    map['districtCode'] = _districtCode;
    map['stateCode'] = _stateCode;
    map['pinCode'] = _pinCode;
    map['abhaType'] = _abhaType;
    map['stateName'] = _stateName;
    map['districtName'] = _districtName;
    map['ABHANumber'] = _aBHANumber;
    map['abhaStatus'] = _abhaStatus;
    return map;
  }

}

/// token : ""
/// expiresIn : 1800
/// refreshToken : ""
/// refreshExpiresIn : 1296000

class Tokens {
  Tokens({
      String? token, 
      num? expiresIn, 
      String? refreshToken, 
      num? refreshExpiresIn,}){
    _token = token;
    _expiresIn = expiresIn;
    _refreshToken = refreshToken;
    _refreshExpiresIn = refreshExpiresIn;
}

  Tokens.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _refreshToken = json['refreshToken'];
    _refreshExpiresIn = json['refreshExpiresIn'];
  }
  String? _token;
  num? _expiresIn;
  String? _refreshToken;
  num? _refreshExpiresIn;
Tokens copyWith({  String? token,
  num? expiresIn,
  String? refreshToken,
  num? refreshExpiresIn,
}) => Tokens(  token: token ?? _token,
  expiresIn: expiresIn ?? _expiresIn,
  refreshToken: refreshToken ?? _refreshToken,
  refreshExpiresIn: refreshExpiresIn ?? _refreshExpiresIn,
);
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  String? get refreshToken => _refreshToken;
  num? get refreshExpiresIn => _refreshExpiresIn;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['refreshToken'] = _refreshToken;
    map['refreshExpiresIn'] = _refreshExpiresIn;
    return map;
  }

}