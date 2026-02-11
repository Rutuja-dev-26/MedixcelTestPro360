/// txnId : "928d39bd-f180-4a7f-a9d0-d97b32ab850d"
/// message : "OTP Verified Successfully"
/// authResult : "success"
/// users : [{"abhaAddress":"rohit121881@abdm","fullName":"Rohit chavan","status":"ACTIVE","kycStatus":"PENDING"},{"abhaAddress":"rohit_1993c@abdm","fullName":"Rohit Chavan","status":"ACTIVE","kycStatus":"PENDING"},{"abhaAddress":"rohit909011@abdm","fullName":"Rohit nfjfhjdjf jfjf","status":"ACTIVE","kycStatus":"PENDING"},{"abhaAddress":"91683575566628@abdm","fullName":"Rohit Mohan Chavan","abhaNumber":"91-6835-7556-6628","status":"ACTIVE","kycStatus":"VERIFIED"}]
/// tokens : {"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5NzAyNzEzMDU3IiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwic3lzdGVtIjoiQUJIQS1BIiwibW9iaWxlIjoiOTcwMjcxMzA1NyIsInR5cCI6IlRyYW5zZmVyIiwiZXhwIjoxNzM0OTU5MTM4LCJpYXQiOjE3MzQ5NTg4MzgsImFiaGFBZGRyZXNzIjpbInJvaGl0MTIxODgxQGFiZG0iLCJyb2hpdF8xOTkzY0BhYmRtIiwicm9oaXQ5MDkwMTFAYWJkbSIsIjkxNjgzNTc1NTY2NjI4QGFiZG0iXSwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwidHhuSWQiOiI5MjhkMzliZC1mMTgwLTRhN2YtYTlkMC1kOTdiMzJhYjg1MGQifQ.VruAm3p56bTkrFocoLlrrL-jD-Ke9SB9Mn-kM4fHCccIQqNb-Z0UXT43Q7GLb9-waaz8Lz3yfEq7vmMGs1M1-WooNYJrIFNlSNqpTfQ8TN5LDiTgt6XBXlQpY92hiv6VzVIv6SF_F_EgSoG-2bKbCcmNM1kRHlHAAU9tB-f2qgKWMKkID-57yQg7KxISw54g2eJISmejsVu4BAQmoJD1VDKNXcCNOICxsdooruTsf7ZO51symABmgGzoWXwpotbNrYyL2CsBUa9iYdf-CAp4vi7ESNSsbgVlYbzzfi55o9B_dYWXa6ct2TIvzt4PJpH6AlSADvioL0YsxVvqpkXW6w","expiresIn":300,"switchProfileEnabled":false}
/// status_code : 200
/// request-id : "3e5d0de9-896c-45b8-bdd0-1cba012e5fb4"

class VerifyOtpAbha {
  VerifyOtpAbha({
      String? txnId, 
      String? message, 
      String? authResult, 
      List<Users>? users, 
      Tokens? tokens, 
      num? statusCode, 
      String? requestid,}){
    _txnId = txnId;
    _message = message;
    _authResult = authResult;
    _users = users;
    _tokens = tokens;
    _statusCode = statusCode;
    _requestid = requestid;
}

  VerifyOtpAbha.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _message = json['message'];
    _authResult = json['authResult'];
    if (json['users'] != null) {
      _users = [];
      json['users'].forEach((v) {
        _users?.add(Users.fromJson(v));
      });
    }
    _tokens = json['tokens'] != null ? Tokens.fromJson(json['tokens']) : null;
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _txnId;
  String? _message;
  String? _authResult;
  List<Users>? _users;
  Tokens? _tokens;
  num? _statusCode;
  String? _requestid;
VerifyOtpAbha copyWith({  String? txnId,
  String? message,
  String? authResult,
  List<Users>? users,
  Tokens? tokens,
  num? statusCode,
  String? requestid,
}) => VerifyOtpAbha(  txnId: txnId ?? _txnId,
  message: message ?? _message,
  authResult: authResult ?? _authResult,
  users: users ?? _users,
  tokens: tokens ?? _tokens,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get txnId => _txnId;
  String? get message => _message;
  String? get authResult => _authResult;
  List<Users>? get users => _users;
  Tokens? get tokens => _tokens;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['message'] = _message;
    map['authResult'] = _authResult;
    if (_users != null) {
      map['users'] = _users?.map((v) => v.toJson()).toList();
    }
    if (_tokens != null) {
      map['tokens'] = _tokens?.toJson();
    }
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}

/// token : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5NzAyNzEzMDU3IiwiY2xpZW50SWQiOiJQbFVTOTFfTUVESVhDRUxfMDAxIiwic3lzdGVtIjoiQUJIQS1BIiwibW9iaWxlIjoiOTcwMjcxMzA1NyIsInR5cCI6IlRyYW5zZmVyIiwiZXhwIjoxNzM0OTU5MTM4LCJpYXQiOjE3MzQ5NTg4MzgsImFiaGFBZGRyZXNzIjpbInJvaGl0MTIxODgxQGFiZG0iLCJyb2hpdF8xOTkzY0BhYmRtIiwicm9oaXQ5MDkwMTFAYWJkbSIsIjkxNjgzNTc1NTY2NjI4QGFiZG0iXSwibG9naW5TdWJqZWN0IjoiTU9CSUxFX0xPR0lOIiwidHhuSWQiOiI5MjhkMzliZC1mMTgwLTRhN2YtYTlkMC1kOTdiMzJhYjg1MGQifQ.VruAm3p56bTkrFocoLlrrL-jD-Ke9SB9Mn-kM4fHCccIQqNb-Z0UXT43Q7GLb9-waaz8Lz3yfEq7vmMGs1M1-WooNYJrIFNlSNqpTfQ8TN5LDiTgt6XBXlQpY92hiv6VzVIv6SF_F_EgSoG-2bKbCcmNM1kRHlHAAU9tB-f2qgKWMKkID-57yQg7KxISw54g2eJISmejsVu4BAQmoJD1VDKNXcCNOICxsdooruTsf7ZO51symABmgGzoWXwpotbNrYyL2CsBUa9iYdf-CAp4vi7ESNSsbgVlYbzzfi55o9B_dYWXa6ct2TIvzt4PJpH6AlSADvioL0YsxVvqpkXW6w"
/// expiresIn : 300
/// switchProfileEnabled : false

class Tokens {
  Tokens({
      String? token, 
      num? expiresIn, 
      bool? switchProfileEnabled,}){
    _token = token;
    _expiresIn = expiresIn;
    _switchProfileEnabled = switchProfileEnabled;
}

  Tokens.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _switchProfileEnabled = json['switchProfileEnabled'];
  }
  String? _token;
  num? _expiresIn;
  bool? _switchProfileEnabled;
Tokens copyWith({  String? token,
  num? expiresIn,
  bool? switchProfileEnabled,
}) => Tokens(  token: token ?? _token,
  expiresIn: expiresIn ?? _expiresIn,
  switchProfileEnabled: switchProfileEnabled ?? _switchProfileEnabled,
);
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  bool? get switchProfileEnabled => _switchProfileEnabled;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['switchProfileEnabled'] = _switchProfileEnabled;
    return map;
  }

}

/// abhaAddress : "rohit121881@abdm"
/// fullName : "Rohit chavan"
/// status : "ACTIVE"
/// kycStatus : "PENDING"

class Users {
  Users({
      String? abhaAddress, 
      String? fullName, 
      String? status, 
      String? kycStatus,}){
    _abhaAddress = abhaAddress;
    _fullName = fullName;
    _status = status;
    _kycStatus = kycStatus;
}

  Users.fromJson(dynamic json) {
    _abhaAddress = json['abhaAddress'];
    _fullName = json['fullName'];
    _status = json['status'];
    _kycStatus = json['kycStatus'];
  }
  String? _abhaAddress;
  String? _fullName;
  String? _status;
  String? _kycStatus;
Users copyWith({  String? abhaAddress,
  String? fullName,
  String? status,
  String? kycStatus,
}) => Users(  abhaAddress: abhaAddress ?? _abhaAddress,
  fullName: fullName ?? _fullName,
  status: status ?? _status,
  kycStatus: kycStatus ?? _kycStatus,
);
  String? get abhaAddress => _abhaAddress;
  String? get fullName => _fullName;
  String? get status => _status;
  String? get kycStatus => _kycStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['abhaAddress'] = _abhaAddress;
    map['fullName'] = _fullName;
    map['status'] = _status;
    map['kycStatus'] = _kycStatus;
    return map;
  }

}