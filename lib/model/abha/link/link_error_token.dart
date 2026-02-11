/// status_code : 202
/// requestId : "c5bdea67-1e09-4c3a-a1b5-f13ad8098018"
/// status : "pending"

class LinkErrorToken {
  LinkErrorToken({
      num? statusCode, 
      String? requestId, 
      String? status,}){
    _statusCode = statusCode;
    _requestId = requestId;
    _status = status;
}

  LinkErrorToken.fromJson(dynamic json) {
    _statusCode = json['status_code'];
    _requestId = json['requestId'];
    _status = json['status'];
  }
  num? _statusCode;
  String? _requestId;
  String? _status;
LinkErrorToken copyWith({  num? statusCode,
  String? requestId,
  String? status,
}) => LinkErrorToken(  statusCode: statusCode ?? _statusCode,
  requestId: requestId ?? _requestId,
  status: status ?? _status,
);
  num? get statusCode => _statusCode;
  String? get requestId => _requestId;
  String? get status => _status;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status_code'] = _statusCode;
    map['requestId'] = _requestId;
    map['status'] = _status;
    return map;
  }

}