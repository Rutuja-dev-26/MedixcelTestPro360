/// txnId : "2b2779bc-241b-4f19-ad1a-d71e48404ce7"
/// healthIdNumber : "2b2779bc-241b-4f19-ad1a-d71e48404ce7"
/// preferredAbhaAddress : "2b2779bc-241b-4f19-ad1a-d71e48404ce7"
/// status : 200
/// request-id : "62c6b50c-67a0-484d-bf7e-db51ba5853e1"

class CreateAbhaAadhaarResponse {
  CreateAbhaAadhaarResponse({
      String? txnId, 
      String? healthIdNumber, 
      String? preferredAbhaAddress, 
      num? status, 
      String? requestid,}){
    _txnId = txnId;
    _healthIdNumber = healthIdNumber;
    _preferredAbhaAddress = preferredAbhaAddress;
    _status = status;
    _requestid = requestid;
}

  CreateAbhaAadhaarResponse.fromJson(dynamic json) {
    _txnId = json['txnId'];
    _healthIdNumber = json['healthIdNumber'];
    _preferredAbhaAddress = json['preferredAbhaAddress'];
    _status = json['status_code'];
    _requestid = json['request-id'];
  }
  String? _txnId;
  String? _healthIdNumber;
  String? _preferredAbhaAddress;
  num? _status;
  String? _requestid;
CreateAbhaAadhaarResponse copyWith({  String? txnId,
  String? healthIdNumber,
  String? preferredAbhaAddress,
  num? status,
  String? requestid,
}) => CreateAbhaAadhaarResponse(  txnId: txnId ?? _txnId,
  healthIdNumber: healthIdNumber ?? _healthIdNumber,
  preferredAbhaAddress: preferredAbhaAddress ?? _preferredAbhaAddress,
  status: status ?? _status,
  requestid: requestid ?? _requestid,
);
  String? get txnId => _txnId;
  String? get healthIdNumber => _healthIdNumber;
  String? get preferredAbhaAddress => _preferredAbhaAddress;
  num? get status => _status;
  String? get requestid => _requestid;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['txnId'] = _txnId;
    map['healthIdNumber'] = _healthIdNumber;
    map['preferredAbhaAddress'] = _preferredAbhaAddress;
    map['status_code'] = _status;
    map['request-id'] = _requestid;
    return map;
  }

}