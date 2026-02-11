/// txnId : "b08cccd1-57c1-4ca0-aeb4-0998b6fa0add"
/// message : "OTP is sent to mobile number ending with ******5625"
/// status_code : 200
/// request-id : "7c45983c-a7bf-4b3a-a969-12c0f004f2b5"

class AbhaMobileGenerateOtp {
  AbhaMobileGenerateOtp({
      String? txnId, 
      String? message, 
      num? statusCode, 
      String? requestid,}){
    _txnId = txnId;
    _message = message;
    _statusCode = statusCode;
    _requestid = requestid;
}

  AbhaMobileGenerateOtp.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _message = json['message'];
    _statusCode = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _txnId;
  String? _message;
  num? _statusCode;
  String? _requestid;
AbhaMobileGenerateOtp copyWith({  String? txnId,
  String? message,
  num? statusCode,
  String? requestid,
}) => AbhaMobileGenerateOtp(  txnId: txnId ?? _txnId,
  message: message ?? _message,
  statusCode: statusCode ?? _statusCode,
  requestid: requestid ?? _requestid,
);
  String? get txnId => _txnId;
  String? get message => _message;
  num? get statusCode => _statusCode;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['message'] = _message;
    map['status_code'] = _statusCode;
    map['request-id'] = _requestid;
    return map;
  }

}