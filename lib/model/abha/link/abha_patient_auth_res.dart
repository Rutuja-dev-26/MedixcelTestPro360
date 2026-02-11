/// request_id : "dba6cef8-495b-4ede-81e3-33c593bf860d"

class AbhaPatientAuthRes {
  AbhaPatientAuthRes({
      String? requestId,}){
    _requestId = requestId;
}

  AbhaPatientAuthRes.fromJson(dynamic json) {
    _requestId = json['request_id'];
  }
  String? _requestId;
AbhaPatientAuthRes copyWith({  String? requestId,
}) => AbhaPatientAuthRes(  requestId: requestId ?? _requestId,
);
  String? get requestId => _requestId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['request_id'] = _requestId;
    return map;
  }

}