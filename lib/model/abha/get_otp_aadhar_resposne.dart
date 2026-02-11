/// txnId : "17bbce2b-b2f1-4975-aa1b-f5012cd27fc6"
/// authResult : "success"
/// message : "Mobile number is now successfully linked to your Account"
/// accounts : [{"ABHANumber":"91-1130-8436-0800"}]
/// status_code : 200
/// request-id : "188f74d0-6181-4de0-85bf-3ea4f21e740f"

class GetOtpAadharResposne {
  GetOtpAadharResposne({
      String? txnId, 
      String? authResult, 
      String? message, 
      List<Accounts>? accounts, 
      num? statusCode, 
      String? requestid,}){
    _txnId = txnId;
    _authResult = authResult;
    _message = message;
    _accounts = accounts;
    _statusCode = statusCode;
    _requestid = requestid;
}

  GetOtpAadharResposne.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _authResult = json['authResult'];
    _message = json['message'];
    if (json['accounts'] != null) {
      _accounts = [];
      json['accounts'].forEach((v) {
        _accounts?.add(Accounts.fromJson(v));
      });
    }
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _txnId;
  String? _authResult;
  String? _message;
  List<Accounts>? _accounts;
  num? _statusCode;
  String? _requestid;
GetOtpAadharResposne copyWith({  String? txnId,
  String? authResult,
  String? message,
  List<Accounts>? accounts,
  num? statusCode,
  String? requestid,
}) => GetOtpAadharResposne(  txnId: txnId ?? _txnId,
  authResult: authResult ?? _authResult,
  message: message ?? _message,
  accounts: accounts ?? _accounts,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get txnId => _txnId;
  String? get authResult => _authResult;
  String? get message => _message;
  List<Accounts>? get accounts => _accounts;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['authResult'] = _authResult;
    map['message'] = _message;
    if (_accounts != null) {
      map['accounts'] = _accounts?.map((v) => v.toJson()).toList();
    }
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}

/// ABHANumber : "91-1130-8436-0800"

class Accounts {
  Accounts({
      String? aBHANumber,}){
    _aBHANumber = aBHANumber;
}

  Accounts.fromJson(dynamic json) {
    _aBHANumber = json['ABHANumber'];
  }
  String? _aBHANumber;
Accounts copyWith({  String? aBHANumber,
}) => Accounts(  aBHANumber: aBHANumber ?? _aBHANumber,
);
  String? get aBHANumber => _aBHANumber;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['ABHANumber'] = _aBHANumber;
    return map;
  }

}