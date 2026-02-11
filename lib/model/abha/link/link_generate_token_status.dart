/// id : 11
/// request_id : "89c57f28-b026-457c-a344-6ca0dc1077b7"
/// entity_id : "1"
/// entity_type : "patient"
/// abha_address : "mahesh18apr@sbx"
/// abha_number : null
/// generate_request : "{\"abhaAddress\":\"mahesh18apr@sbx\",\"name\":\"Maheswar sahoo\",\"gender\":\"M\",\"yearOfBirth\":1993,\"added_by\":5}"
/// generate_response : "{\"status_code\":202,\"requestId\":\"89c57f28-b026-457c-a344-6ca0dc1077b7\",\"status\":\"pending\"}"
/// on_generate_request : "{\"abhaAddress\":\"mahesh18apr@sbx\",\"linkToken\":\"eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAwMTE1Nl8yIiwic3ViIjoibWFoZXNoMThhcHJAc2J4IiwiYWJoYU51bWJlciI6bnVsbCwiZXhwIjoxNzUwMzkzODI5LCJpYXQiOjE3MzQ2MjU4MjksInRyYW5zYWN0aW9uSWQiOiI0NGFjZDk3Ny05MDNlLTQzMzgtYTkzOC03MzQzZWE2OGI2ZDIiLCJhYmhhQWRkcmVzcyI6Im1haGVzaDE4YXByQHNieCJ9.fZPFZiY9PDYoKbjEn1g9VWlpEfD8N_E9qWGsJyjZRILnXABzR5hnhic1SivCAv1uHR-Iih780xHCRWDpugxNXh-UFXSPAF6rAlh7GbP1j41SQdUcofRHLw_oR32doKo0d1Bxa8JEozMj6t-Bu-b0WTpDXYPUtP0mmBZzzxddJHszenieFL9Fv6jNqbvEqpulB8tYIbghgXDhl3YCSjQuAvUIl2olzn16YvHmvxZ4NHJ2GOo3xtrmyKc66yk6-SCTdVI6WrtB4POQ8sgv1jlSWf36M3BL_vcc8CU94eQ7IHzvbR-tMlWlnEUPLRYklimmiIeuun_Jvfz_FPoCgtyEuA\",\"response\":{\"requestId\":\"89c57f28-b026-457c-a344-6ca0dc1077b7\"},\"requestId\":\"89c57f28-b026-457c-a344-6ca0dc1077b7\"}"
/// on_generate_response : "{\"success\":true}"
/// access_token : "eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAwMTE1Nl8yIiwic3ViIjoibWFoZXNoMThhcHJAc2J4IiwiYWJoYU51bWJlciI6bnVsbCwiZXhwIjoxNzUwMzkzODI5LCJpYXQiOjE3MzQ2MjU4MjksInRyYW5zYWN0aW9uSWQiOiI0NGFjZDk3Ny05MDNlLTQzMzgtYTkzOC03MzQzZWE2OGI2ZDIiLCJhYmhhQWRkcmVzcyI6Im1haGVzaDE4YXByQHNieCJ9.fZPFZiY9PDYoKbjEn1g9VWlpEfD8N_E9qWGsJyjZRILnXABzR5hnhic1SivCAv1uHR-Iih780xHCRWDpugxNXh-UFXSPAF6rAlh7GbP1j41SQdUcofRHLw_oR32doKo0d1Bxa8JEozMj6t-Bu-b0WTpDXYPUtP0mmBZzzxddJHszenieFL9Fv6jNqbvEqpulB8tYIbghgXDhl3YCSjQuAvUIl2olzn16YvHmvxZ4NHJ2GOo3xtrmyKc66yk6-SCTdVI6WrtB4POQ8sgv1jlSWf36M3BL_vcc8CU94eQ7IHzvbR-tMlWlnEUPLRYklimmiIeuun_Jvfz_FPoCgtyEuA"
/// hip_id : "IN2710001156_2"
/// hfr_id : "IN2710001156"
/// added_by : 5
/// status : "completed"
/// client_id : 1
/// created_at : "2024-12-19T16:30:28.000000Z"
/// updated_at : "2024-12-19T16:30:30.000000Z"

class LinkGenerateTokenStatus {
  LinkGenerateTokenStatus({
      num? id, 
      String? requestId, 
      String? entityId, 
      String? entityType, 
      String? abhaAddress, 
      dynamic abhaNumber, 
      String? generateRequest, 
      String? generateResponse, 
      String? onGenerateRequest, 
      String? onGenerateResponse, 
      String? accessToken, 
      String? hipId, 
      String? hfrId, 
      num? addedBy, 
      String? status, 
      num? clientId, 
      String? createdAt, 
      String? updatedAt,}){
    _id = id;
    _requestId = requestId;
    _entityId = entityId;
    _entityType = entityType;
    _abhaAddress = abhaAddress;
    _abhaNumber = abhaNumber;
    _generateRequest = generateRequest;
    _generateResponse = generateResponse;
    _onGenerateRequest = onGenerateRequest;
    _onGenerateResponse = onGenerateResponse;
    _accessToken = accessToken;
    _hipId = hipId;
    _hfrId = hfrId;
    _addedBy = addedBy;
    _status = status;
    _clientId = clientId;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
}

  LinkGenerateTokenStatus.fromJson(dynamic json) {
    _id = json['id'];
    _requestId = json['request_id'];
    _entityId = json['entity_id'];
    _entityType = json['entity_type'];
    _abhaAddress = json['abha_address'];
    _abhaNumber = json['abha_number'];
    _generateRequest = json['generate_request'];
    _generateResponse = json['generate_response'];
    _onGenerateRequest = json['on_generate_request'];
    _onGenerateResponse = json['on_generate_response'];
    _accessToken = json['access_token'];
    _hipId = json['hip_id'];
    _hfrId = json['hfr_id'];
    _addedBy = json['added_by'];
    _status = json['status'];
    _clientId = json['client_id'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }
  num? _id;
  String? _requestId;
  String? _entityId;
  String? _entityType;
  String? _abhaAddress;
  dynamic _abhaNumber;
  String? _generateRequest;
  String? _generateResponse;
  String? _onGenerateRequest;
  String? _onGenerateResponse;
  String? _accessToken;
  String? _hipId;
  String? _hfrId;
  num? _addedBy;
  String? _status;
  num? _clientId;
  String? _createdAt;
  String? _updatedAt;
LinkGenerateTokenStatus copyWith({  num? id,
  String? requestId,
  String? entityId,
  String? entityType,
  String? abhaAddress,
  dynamic abhaNumber,
  String? generateRequest,
  String? generateResponse,
  String? onGenerateRequest,
  String? onGenerateResponse,
  String? accessToken,
  String? hipId,
  String? hfrId,
  num? addedBy,
  String? status,
  num? clientId,
  String? createdAt,
  String? updatedAt,
}) => LinkGenerateTokenStatus(  id: id ?? _id,
  requestId: requestId ?? _requestId,
  entityId: entityId ?? _entityId,
  entityType: entityType ?? _entityType,
  abhaAddress: abhaAddress ?? _abhaAddress,
  abhaNumber: abhaNumber ?? _abhaNumber,
  generateRequest: generateRequest ?? _generateRequest,
  generateResponse: generateResponse ?? _generateResponse,
  onGenerateRequest: onGenerateRequest ?? _onGenerateRequest,
  onGenerateResponse: onGenerateResponse ?? _onGenerateResponse,
  accessToken: accessToken ?? _accessToken,
  hipId: hipId ?? _hipId,
  hfrId: hfrId ?? _hfrId,
  addedBy: addedBy ?? _addedBy,
  status: status ?? _status,
  clientId: clientId ?? _clientId,
  createdAt: createdAt ?? _createdAt,
  updatedAt: updatedAt ?? _updatedAt,
);
  num? get id => _id;
  String? get requestId => _requestId;
  String? get entityId => _entityId;
  String? get entityType => _entityType;
  String? get abhaAddress => _abhaAddress;
  dynamic get abhaNumber => _abhaNumber;
  String? get generateRequest => _generateRequest;
  String? get generateResponse => _generateResponse;
  String? get onGenerateRequest => _onGenerateRequest;
  String? get onGenerateResponse => _onGenerateResponse;
  String? get accessToken => _accessToken;
  String? get hipId => _hipId;
  String? get hfrId => _hfrId;
  num? get addedBy => _addedBy;
  String? get status => _status;
  num? get clientId => _clientId;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['request_id'] = _requestId;
    map['entity_id'] = _entityId;
    map['entity_type'] = _entityType;
    map['abha_address'] = _abhaAddress;
    map['abha_number'] = _abhaNumber;
    map['generate_request'] = _generateRequest;
    map['generate_response'] = _generateResponse;
    map['on_generate_request'] = _onGenerateRequest;
    map['on_generate_response'] = _onGenerateResponse;
    map['access_token'] = _accessToken;
    map['hip_id'] = _hipId;
    map['hfr_id'] = _hfrId;
    map['added_by'] = _addedBy;
    map['status'] = _status;
    map['client_id'] = _clientId;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }

}