/// status : "completed"
/// message : null
/// health_id : "91113084360800@sbx"
/// auth : {"accessToken":"eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6ImFrc2h5YS1jYXJlLWhvc3BpdGFsLWhpcCIsInN1YiI6IjkxMTEzMDg0MzYwODAwQHNieCIsInBhdGllbnRJZCI6IjkxMTEzMDg0MzYwODAwQHNieCIsImFiaGFOdW1iZXIiOjkxMTEzMDg0MzYwODAwLCJleHAiOjE3NDYxNTA0NjMsImlhdCI6MTczMDM4MjQ2MywidHJhbnNhY3Rpb25JZCI6IjUwZWIyMWY2LWVkMTAtNGQwMy1iNTIzLWZlZTJhYjdlNzQ4MiIsImFiaGFBZGRyZXNzIjoiOTExMTMwODQzNjA4MDBAc2J4In0.V5S-FfNxQjSZwx_lPYibLQZagmRwIUyN2npJY0LpARH7Y_8hPpbZLLNGIssE6gTV4X0R1UVyHNOsxQn0FS1ebk96hNaFBHAX-D9pwq09nSPro-F3gQ1nD1hUihzivG2ixoalVqbNpHk3C7IYD6NZY4TfD12tiZEi7-DVAHFYljZMZvzyGB0-VVIHI5ZyWIWNaV0Pjo2Gw6pXAqHCqtigNyXHPFT8ALURN2BKJa_KhKFwhoHyW_iR3qYBnIa60DO71kD_ybItgFx8L-5swBaSElgDyBSINMd3q-rdp_qtWrkFKoFRapHIeueiL8Juwa2h_fpvz9MstgiYmP7t-6sEuQ","validity":{"purpose":"KYC_AND_LINK","requester":{"type":"HIP","id":"akshya-care-hospital-hip"},"expiry":"2025-04-29T13:47:43.793Z","limit":"1"},"patient":{"id":"91113084360800@sbx","name":"Rohit Mohan Chavan","gender":"M","yearOfBirth":1993,"dayOfBirth":26,"monthOfBirth":7,"address":{"line":"building no/L-04,flat no-306, plot no-9,hansdhwani, roadpali, sector-15, Kalamboli Node, Raigarh, Maharashtra","district":"RAIGAD","state":"MAHARASHTRA","pincode":null},"identifiers":[{"type":"MOBILE","value":"9702713057"},{"type":"NDHM_HEALTH_NUMBER","value":"91113084360800"}]}}

class GetStatus {
  GetStatus({
      String? status, 
      dynamic message, 
      String? healthId, 
      Auth? auth,}){
    _status = status;
    _message = message;
    _healthId = healthId;
    _auth = auth;
}

  GetStatus.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    _healthId = json['health_id'];
    _auth = json['auth'] != null ? Auth.fromJson(json['auth']) : null;
  }
  String? _status;
  dynamic _message;
  String? _healthId;
  Auth? _auth;
GetStatus copyWith({  String? status,
  dynamic message,
  String? healthId,
  Auth? auth,
}) => GetStatus(  status: status ?? _status,
  message: message ?? _message,
  healthId: healthId ?? _healthId,
  auth: auth ?? _auth,
);
  String? get status => _status;
  dynamic get message => _message;
  String? get healthId => _healthId;
  Auth? get auth => _auth;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    map['message'] = _message;
    map['health_id'] = _healthId;
    if (_auth != null) {
      map['auth'] = _auth?.toJson();
    }
    return map;
  }

}

/// accessToken : "eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6ImFrc2h5YS1jYXJlLWhvc3BpdGFsLWhpcCIsInN1YiI6IjkxMTEzMDg0MzYwODAwQHNieCIsInBhdGllbnRJZCI6IjkxMTEzMDg0MzYwODAwQHNieCIsImFiaGFOdW1iZXIiOjkxMTEzMDg0MzYwODAwLCJleHAiOjE3NDYxNTA0NjMsImlhdCI6MTczMDM4MjQ2MywidHJhbnNhY3Rpb25JZCI6IjUwZWIyMWY2LWVkMTAtNGQwMy1iNTIzLWZlZTJhYjdlNzQ4MiIsImFiaGFBZGRyZXNzIjoiOTExMTMwODQzNjA4MDBAc2J4In0.V5S-FfNxQjSZwx_lPYibLQZagmRwIUyN2npJY0LpARH7Y_8hPpbZLLNGIssE6gTV4X0R1UVyHNOsxQn0FS1ebk96hNaFBHAX-D9pwq09nSPro-F3gQ1nD1hUihzivG2ixoalVqbNpHk3C7IYD6NZY4TfD12tiZEi7-DVAHFYljZMZvzyGB0-VVIHI5ZyWIWNaV0Pjo2Gw6pXAqHCqtigNyXHPFT8ALURN2BKJa_KhKFwhoHyW_iR3qYBnIa60DO71kD_ybItgFx8L-5swBaSElgDyBSINMd3q-rdp_qtWrkFKoFRapHIeueiL8Juwa2h_fpvz9MstgiYmP7t-6sEuQ"
/// validity : {"purpose":"KYC_AND_LINK","requester":{"type":"HIP","id":"akshya-care-hospital-hip"},"expiry":"2025-04-29T13:47:43.793Z","limit":"1"}
/// patient : {"id":"91113084360800@sbx","name":"Rohit Mohan Chavan","gender":"M","yearOfBirth":1993,"dayOfBirth":26,"monthOfBirth":7,"address":{"line":"building no/L-04,flat no-306, plot no-9,hansdhwani, roadpali, sector-15, Kalamboli Node, Raigarh, Maharashtra","district":"RAIGAD","state":"MAHARASHTRA","pincode":null},"identifiers":[{"type":"MOBILE","value":"9702713057"},{"type":"NDHM_HEALTH_NUMBER","value":"91113084360800"}]}

class Auth {
  Auth({
      String? accessToken, 
      Validity? validity, 
      Patient? patient,}){
    _accessToken = accessToken;
    _validity = validity;
    _patient = patient;
}

  Auth.fromJson(dynamic json) {
    _accessToken = json['accessToken'];
    _validity = json['validity'] != null ? Validity.fromJson(json['validity']) : null;
    _patient = json['patient'] != null ? Patient.fromJson(json['patient']) : null;
  }
  String? _accessToken;
  Validity? _validity;
  Patient? _patient;
Auth copyWith({  String? accessToken,
  Validity? validity,
  Patient? patient,
}) => Auth(  accessToken: accessToken ?? _accessToken,
  validity: validity ?? _validity,
  patient: patient ?? _patient,
);
  String? get accessToken => _accessToken;
  Validity? get validity => _validity;
  Patient? get patient => _patient;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['accessToken'] = _accessToken;
    if (_validity != null) {
      map['validity'] = _validity?.toJson();
    }
    if (_patient != null) {
      map['patient'] = _patient?.toJson();
    }
    return map;
  }

}

/// id : "91113084360800@sbx"
/// name : "Rohit Mohan Chavan"
/// gender : "M"
/// yearOfBirth : 1993
/// dayOfBirth : 26
/// monthOfBirth : 7
/// address : {"line":"building no/L-04,flat no-306, plot no-9,hansdhwani, roadpali, sector-15, Kalamboli Node, Raigarh, Maharashtra","district":"RAIGAD","state":"MAHARASHTRA","pincode":null}
/// identifiers : [{"type":"MOBILE","value":"9702713057"},{"type":"NDHM_HEALTH_NUMBER","value":"91113084360800"}]

class Patient {
  Patient({
      String? id, 
      String? name, 
      String? gender, 
      num? yearOfBirth, 
      num? dayOfBirth, 
      num? monthOfBirth, 
      Address? address, 
      List<Identifiers>? identifiers,}){
    _id = id;
    _name = name;
    _gender = gender;
    _yearOfBirth = yearOfBirth;
    _dayOfBirth = dayOfBirth;
    _monthOfBirth = monthOfBirth;
    _address = address;
    _identifiers = identifiers;
}

  Patient.fromJson(dynamic json) {
    _id = json['id'];
    _name = json['name'];
    _gender = json['gender'];
    _yearOfBirth = json['yearOfBirth'];
    _dayOfBirth = json['dayOfBirth'];
    _monthOfBirth = json['monthOfBirth'];
    _address = json['address'] != null ? Address.fromJson(json['address']) : null;
    if (json['identifiers'] != null) {
      _identifiers = [];
      json['identifiers'].forEach((v) {
        _identifiers?.add(Identifiers.fromJson(v));
      });
    }
  }
  String? _id;
  String? _name;
  String? _gender;
  num? _yearOfBirth;
  num? _dayOfBirth;
  num? _monthOfBirth;
  Address? _address;
  List<Identifiers>? _identifiers;
Patient copyWith({  String? id,
  String? name,
  String? gender,
  num? yearOfBirth,
  num? dayOfBirth,
  num? monthOfBirth,
  Address? address,
  List<Identifiers>? identifiers,
}) => Patient(  id: id ?? _id,
  name: name ?? _name,
  gender: gender ?? _gender,
  yearOfBirth: yearOfBirth ?? _yearOfBirth,
  dayOfBirth: dayOfBirth ?? _dayOfBirth,
  monthOfBirth: monthOfBirth ?? _monthOfBirth,
  address: address ?? _address,
  identifiers: identifiers ?? _identifiers,
);
  String? get id => _id;
  String? get name => _name;
  String? get gender => _gender;
  num? get yearOfBirth => _yearOfBirth;
  num? get dayOfBirth => _dayOfBirth;
  num? get monthOfBirth => _monthOfBirth;
  Address? get address => _address;
  List<Identifiers>? get identifiers => _identifiers;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name'] = _name;
    map['gender'] = _gender;
    map['yearOfBirth'] = _yearOfBirth;
    map['dayOfBirth'] = _dayOfBirth;
    map['monthOfBirth'] = _monthOfBirth;
    if (_address != null) {
      map['address'] = _address?.toJson();
    }
    if (_identifiers != null) {
      map['identifiers'] = _identifiers?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// type : "MOBILE"
/// value : "9702713057"

class Identifiers {
  Identifiers({
      String? type, 
      String? value,}){
    _type = type;
    _value = value;
}

  Identifiers.fromJson(dynamic json) {
    _type = json['type'];
    _value = json['value'];
  }
  String? _type;
  String? _value;
Identifiers copyWith({  String? type,
  String? value,
}) => Identifiers(  type: type ?? _type,
  value: value ?? _value,
);
  String? get type => _type;
  String? get value => _value;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['type'] = _type;
    map['value'] = _value;
    return map;
  }

}

/// line : "building no/L-04,flat no-306, plot no-9,hansdhwani, roadpali, sector-15, Kalamboli Node, Raigarh, Maharashtra"
/// district : "RAIGAD"
/// state : "MAHARASHTRA"
/// pincode : null

class Address {
  Address({
      String? line, 
      String? district, 
      String? state, 
      dynamic pincode,}){
    _line = line;
    _district = district;
    _state = state;
    _pincode = pincode;
}

  Address.fromJson(dynamic json) {
    _line = json['line'];
    _district = json['district'];
    _state = json['state'];
    _pincode = json['pincode'];
  }
  String? _line;
  String? _district;
  String? _state;
  dynamic _pincode;
Address copyWith({  String? line,
  String? district,
  String? state,
  dynamic pincode,
}) => Address(  line: line ?? _line,
  district: district ?? _district,
  state: state ?? _state,
  pincode: pincode ?? _pincode,
);
  String? get line => _line;
  String? get district => _district;
  String? get state => _state;
  dynamic get pincode => _pincode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['line'] = _line;
    map['district'] = _district;
    map['state'] = _state;
    map['pincode'] = _pincode;
    return map;
  }

}

/// purpose : "KYC_AND_LINK"
/// requester : {"type":"HIP","id":"akshya-care-hospital-hip"}
/// expiry : "2025-04-29T13:47:43.793Z"
/// limit : "1"

class Validity {
  Validity({
      String? purpose, 
      Requester? requester, 
      String? expiry, 
      String? limit,}){
    _purpose = purpose;
    _requester = requester;
    _expiry = expiry;
    _limit = limit;
}

  Validity.fromJson(dynamic json) {
    _purpose = json['purpose'];
    _requester = json['requester'] != null ? Requester.fromJson(json['requester']) : null;
    _expiry = json['expiry'];
    _limit = json['limit'];
  }
  String? _purpose;
  Requester? _requester;
  String? _expiry;
  String? _limit;
Validity copyWith({  String? purpose,
  Requester? requester,
  String? expiry,
  String? limit,
}) => Validity(  purpose: purpose ?? _purpose,
  requester: requester ?? _requester,
  expiry: expiry ?? _expiry,
  limit: limit ?? _limit,
);
  String? get purpose => _purpose;
  Requester? get requester => _requester;
  String? get expiry => _expiry;
  String? get limit => _limit;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['purpose'] = _purpose;
    if (_requester != null) {
      map['requester'] = _requester?.toJson();
    }
    map['expiry'] = _expiry;
    map['limit'] = _limit;
    return map;
  }

}

/// type : "HIP"
/// id : "akshya-care-hospital-hip"

class Requester {
  Requester({
      String? type, 
      String? id,}){
    _type = type;
    _id = id;
}

  Requester.fromJson(dynamic json) {
    _type = json['type'];
    _id = json['id'];
  }
  String? _type;
  String? _id;
Requester copyWith({  String? type,
  String? id,
}) => Requester(  type: type ?? _type,
  id: id ?? _id,
);
  String? get type => _type;
  String? get id => _id;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['type'] = _type;
    map['id'] = _id;
    return map;
  }

}