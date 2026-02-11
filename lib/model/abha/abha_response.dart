/// sessionId : "de11eb1e-d4f8-4170-9200-c609d9ea573a"
/// status_code : 200

class AbhaResponse {
  AbhaResponse({
      String? sessionId, 
      num? statusCode,}){
    _sessionId = sessionId;
    _statusCode = statusCode;
}

  AbhaResponse.fromJson(dynamic json) {
    _sessionId = json['sessionId'];
    _statusCode = json['status_code'];
  }
  String? _sessionId;
  num? _statusCode;
AbhaResponse copyWith({  String? sessionId,
  num? statusCode,
}) => AbhaResponse(  sessionId: sessionId ?? _sessionId,
  statusCode: statusCode ?? _statusCode,
);
  String? get sessionId => _sessionId;
  num? get statusCode => _statusCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sessionId'] = _sessionId;
    map['status_code'] = _statusCode;
    return map;
  }

}