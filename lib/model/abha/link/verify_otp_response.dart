/// txnId : "1f67aacc-cf30-44e1-bcdc-cbe0deb29e60"
/// message : "OTP verified successfully"
/// authResult : "success"
/// users : [{"abhaAddress":"91113084360800@sbx","fullName":"Rohit Mohan Chavan","abhaNumber":"91-1130-8436-0800","status":"ACTIVE","kycStatus":"VERIFIED"}]
/// tokens : {"token":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5MTExMzA4NDM2MDgwMEBzYngiLCJjbGllbnRJZCI6IlBUUExfMTYyNjk4IiwicmVxdWVzdGVySWQiOiJBQkhBLVdFQiIsInN5c3RlbSI6IkFCSEEtQSIsIm1vYmlsZSI6Ijk3MDI3MTMwNTciLCJ0eXAiOiJUcmFuc2FjdGlvbiIsImV4cCI6MTczMDIwMDk3MywiaGVhbHRoSWROdW1iZXIiOiI5MS0xMTMwLTg0MzYtMDgwMCIsImlhdCI6MTczMDE5OTE3MywicGhyQWRkcmVzcyI6IjkxMTEzMDg0MzYwODAwQHNieCIsImFiaGFBZGRyZXNzIjoiOTExMTMwODQzNjA4MDBAc2J4IiwidHhuSWQiOiIxZjY3YWFjYy1jZjMwLTQ0ZTEtYmNkYy1jYmUwZGViMjllNjAifQ.mjS9oqpN6lw2Xx9l-gWsshqLsnMt_7D62kjchzLBFD_q8HPvsmnl9rGwIkd3NT6T2ICG4mox5N1V7mXq6CPr7DETdTdq-tkw47Ko6WtVfjY9kVo805z9a1JreV1SrRi3Vf5iYOX6v3HDe0DwnOiJZjCGbVPZ0QRbetpLZE0uMNHdqEhai1ph2qBavS3m5jQH7qev3NpDT87aeme4Cd7AMlFWq8E2T1IjVlg9-BBOteklrPAHrPd5pHbbV1YtWG8SNlJ9p2bReRlz_CHU4i-Krt_rCbWA-PL-DiaasIjwbWG_jKiBDla97y3E905t5t1uKcZGZGHXaPe6QG2Ejb7PjZsvtUvQMLnH1-13Fzf4xthlABF5hNu1PR5Bcit6UWLqBZ-K7SC6HITRh0F1vntm4r0LFexy4xHNw6llzkSBgcZArAjSCMg845KRBmTHI9Qz79O2e82rOsz-bovKd04oLMDW_iB6DwC0mdUO4pRtCiiDWCfPp-xdOKArZkCBMHLZIzv31bMt_JmqACTIxsN0hiE01Meg6Rt9IQwEANNcV-S1pBUy4DOx0ZfBk5KYDNfALn56sl2fh_gns8-4AnKhihzW1_tHe7r2yC4mYo2E6ue12TBb0Ao8crC31XPd-BvZ37MQjkEeSsCX_aUPPj6OmUeK5hC6Vx0mu3yxTMjsEBI","expiresIn":1800,"refreshToken":"eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5MTExMzA4NDM2MDgwMEBzYngiLCJjbGllbnRJZCI6IlBUUExfMTYyNjk4Iiwic3lzdGVtIjoiQUJIQS1BIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTczMTQ5NTE3MywiaWF0IjoxNzMwMTk5MTczfQ.L7cDaFsUrZuFR_aXmKciMUA3CfiJy5rLMaaOlS1A9LV0s-6iP7dxbVEK0_WtKf3oFoYyH2l8c8wn6Cym5s_jm6n4EVcYkxa19SSlXBMvJ_JxNM-sj47-OJnodMIPD0DdWin7SaFPF-_iLv-cod84L7ijPYG_EEd-WPYHLYGLoMbO5rNKthrf6X5ZjjtdSXhFzKtnmyQoWLTl-Z4wwGU1m1cAoaZ1gYKjhHiS-laVpQWkf69K0Nu6JMofkzQGNMERHrZsrmbtKoxRjX55uE6aBFw01U5fxCtwifav9waf8qjlQFYTC7S-WwgQMEjhGODbs5vqdhpCFo37KzkZtRfSQilpKsZZMvJiP2olAEYFlZHTg6wiyx-Cy8cAyNq0wARbt58QoDvA10oVq99-lc_LxEVJe0jxl4cLiW1f6h7YnT4k0IxUFo30TzvVtYUqPlq_mPvG8D85e6vBsgnGP0OVlHDZwSW98dBi2IYMWDj1E5bgZa5UQ9Ei46zvMM56K3gHl4VO5dg0HM8pJff5RyXJrYGOMpTK3G8j5ytjoi1KDfYuHZNbIrGWg6YcjjmwvCu7aQSpnuJwt_-8gW30XiTRv6FrVDLeP8kKTrs62SYEyhawEGxB2g8xgCC8RiqOQQ4mSjxAKwrlNVGY3_nXG_0-rTMPk7TRzuD-NRI1KHxmguE","refreshExpiresIn":1296000,"switchProfileEnabled":false}
/// status_code : 200
/// request-id : "c287c6c2-14b1-4e3b-b6cf-1decf7e95a7a"

class VerifyOtpResponse {
  VerifyOtpResponse({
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

  VerifyOtpResponse.fromJson(dynamic json) {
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
VerifyOtpResponse copyWith({  String? txnId,
  String? message,
  String? authResult,
  List<Users>? users,
  Tokens? tokens,
  num? statusCode,
  String? requestid,
}) => VerifyOtpResponse(  txnId: txnId ?? _txnId,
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

/// token : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5MTExMzA4NDM2MDgwMEBzYngiLCJjbGllbnRJZCI6IlBUUExfMTYyNjk4IiwicmVxdWVzdGVySWQiOiJBQkhBLVdFQiIsInN5c3RlbSI6IkFCSEEtQSIsIm1vYmlsZSI6Ijk3MDI3MTMwNTciLCJ0eXAiOiJUcmFuc2FjdGlvbiIsImV4cCI6MTczMDIwMDk3MywiaGVhbHRoSWROdW1iZXIiOiI5MS0xMTMwLTg0MzYtMDgwMCIsImlhdCI6MTczMDE5OTE3MywicGhyQWRkcmVzcyI6IjkxMTEzMDg0MzYwODAwQHNieCIsImFiaGFBZGRyZXNzIjoiOTExMTMwODQzNjA4MDBAc2J4IiwidHhuSWQiOiIxZjY3YWFjYy1jZjMwLTQ0ZTEtYmNkYy1jYmUwZGViMjllNjAifQ.mjS9oqpN6lw2Xx9l-gWsshqLsnMt_7D62kjchzLBFD_q8HPvsmnl9rGwIkd3NT6T2ICG4mox5N1V7mXq6CPr7DETdTdq-tkw47Ko6WtVfjY9kVo805z9a1JreV1SrRi3Vf5iYOX6v3HDe0DwnOiJZjCGbVPZ0QRbetpLZE0uMNHdqEhai1ph2qBavS3m5jQH7qev3NpDT87aeme4Cd7AMlFWq8E2T1IjVlg9-BBOteklrPAHrPd5pHbbV1YtWG8SNlJ9p2bReRlz_CHU4i-Krt_rCbWA-PL-DiaasIjwbWG_jKiBDla97y3E905t5t1uKcZGZGHXaPe6QG2Ejb7PjZsvtUvQMLnH1-13Fzf4xthlABF5hNu1PR5Bcit6UWLqBZ-K7SC6HITRh0F1vntm4r0LFexy4xHNw6llzkSBgcZArAjSCMg845KRBmTHI9Qz79O2e82rOsz-bovKd04oLMDW_iB6DwC0mdUO4pRtCiiDWCfPp-xdOKArZkCBMHLZIzv31bMt_JmqACTIxsN0hiE01Meg6Rt9IQwEANNcV-S1pBUy4DOx0ZfBk5KYDNfALn56sl2fh_gns8-4AnKhihzW1_tHe7r2yC4mYo2E6ue12TBb0Ao8crC31XPd-BvZ37MQjkEeSsCX_aUPPj6OmUeK5hC6Vx0mu3yxTMjsEBI"
/// expiresIn : 1800
/// refreshToken : "eyJhbGciOiJSUzUxMiJ9.eyJzdWIiOiI5MTExMzA4NDM2MDgwMEBzYngiLCJjbGllbnRJZCI6IlBUUExfMTYyNjk4Iiwic3lzdGVtIjoiQUJIQS1BIiwidHlwIjoiUmVmcmVzaCIsImV4cCI6MTczMTQ5NTE3MywiaWF0IjoxNzMwMTk5MTczfQ.L7cDaFsUrZuFR_aXmKciMUA3CfiJy5rLMaaOlS1A9LV0s-6iP7dxbVEK0_WtKf3oFoYyH2l8c8wn6Cym5s_jm6n4EVcYkxa19SSlXBMvJ_JxNM-sj47-OJnodMIPD0DdWin7SaFPF-_iLv-cod84L7ijPYG_EEd-WPYHLYGLoMbO5rNKthrf6X5ZjjtdSXhFzKtnmyQoWLTl-Z4wwGU1m1cAoaZ1gYKjhHiS-laVpQWkf69K0Nu6JMofkzQGNMERHrZsrmbtKoxRjX55uE6aBFw01U5fxCtwifav9waf8qjlQFYTC7S-WwgQMEjhGODbs5vqdhpCFo37KzkZtRfSQilpKsZZMvJiP2olAEYFlZHTg6wiyx-Cy8cAyNq0wARbt58QoDvA10oVq99-lc_LxEVJe0jxl4cLiW1f6h7YnT4k0IxUFo30TzvVtYUqPlq_mPvG8D85e6vBsgnGP0OVlHDZwSW98dBi2IYMWDj1E5bgZa5UQ9Ei46zvMM56K3gHl4VO5dg0HM8pJff5RyXJrYGOMpTK3G8j5ytjoi1KDfYuHZNbIrGWg6YcjjmwvCu7aQSpnuJwt_-8gW30XiTRv6FrVDLeP8kKTrs62SYEyhawEGxB2g8xgCC8RiqOQQ4mSjxAKwrlNVGY3_nXG_0-rTMPk7TRzuD-NRI1KHxmguE"
/// refreshExpiresIn : 1296000
/// switchProfileEnabled : false

class Tokens {
  Tokens({
      String? token, 
      num? expiresIn, 
      String? refreshToken, 
      num? refreshExpiresIn, 
      bool? switchProfileEnabled,}){
    _token = token;
    _expiresIn = expiresIn;
    _refreshToken = refreshToken;
    _refreshExpiresIn = refreshExpiresIn;
    _switchProfileEnabled = switchProfileEnabled;
}

  Tokens.fromJson(dynamic json) {
    _token = json['token'];
    _expiresIn = json['expiresIn'];
    _refreshToken = json['refreshToken'];
    _refreshExpiresIn = json['refreshExpiresIn'];
    _switchProfileEnabled = json['switchProfileEnabled'];
  }
  String? _token;
  num? _expiresIn;
  String? _refreshToken;
  num? _refreshExpiresIn;
  bool? _switchProfileEnabled;
Tokens copyWith({  String? token,
  num? expiresIn,
  String? refreshToken,
  num? refreshExpiresIn,
  bool? switchProfileEnabled,
}) => Tokens(  token: token ?? _token,
  expiresIn: expiresIn ?? _expiresIn,
  refreshToken: refreshToken ?? _refreshToken,
  refreshExpiresIn: refreshExpiresIn ?? _refreshExpiresIn,
  switchProfileEnabled: switchProfileEnabled ?? _switchProfileEnabled,
);
  String? get token => _token;
  num? get expiresIn => _expiresIn;
  String? get refreshToken => _refreshToken;
  num? get refreshExpiresIn => _refreshExpiresIn;
  bool? get switchProfileEnabled => _switchProfileEnabled;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = _token;
    map['expiresIn'] = _expiresIn;
    map['refreshToken'] = _refreshToken;
    map['refreshExpiresIn'] = _refreshExpiresIn;
    map['switchProfileEnabled'] = _switchProfileEnabled;
    return map;
  }

}

/// abhaAddress : "91113084360800@sbx"
/// fullName : "Rohit Mohan Chavan"
/// abhaNumber : "91-1130-8436-0800"
/// status : "ACTIVE"
/// kycStatus : "VERIFIED"

class Users {
  Users({
      String? abhaAddress, 
      String? fullName, 
      String? abhaNumber, 
      String? status, 
      String? kycStatus,}){
    _abhaAddress = abhaAddress;
    _fullName = fullName;
    _abhaNumber = abhaNumber;
    _status = status;
    _kycStatus = kycStatus;
}

  Users.fromJson(dynamic json) {
    _abhaAddress = json['abhaAddress'];
    _fullName = json['fullName'];
    _abhaNumber = json['abhaNumber'];
    _status = json['status'];
    _kycStatus = json['kycStatus'];
  }
  String? _abhaAddress;
  String? _fullName;
  String? _abhaNumber;
  String? _status;
  String? _kycStatus;
Users copyWith({  String? abhaAddress,
  String? fullName,
  String? abhaNumber,
  String? status,
  String? kycStatus,
}) => Users(  abhaAddress: abhaAddress ?? _abhaAddress,
  fullName: fullName ?? _fullName,
  abhaNumber: abhaNumber ?? _abhaNumber,
  status: status ?? _status,
  kycStatus: kycStatus ?? _kycStatus,
);
  String? get abhaAddress => _abhaAddress;
  String? get fullName => _fullName;
  String? get abhaNumber => _abhaNumber;
  String? get status => _status;
  String? get kycStatus => _kycStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['abhaAddress'] = _abhaAddress;
    map['fullName'] = _fullName;
    map['abhaNumber'] = _abhaNumber;
    map['status'] = _status;
    map['kycStatus'] = _kycStatus;
    return map;
  }

}