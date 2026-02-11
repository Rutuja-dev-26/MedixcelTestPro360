/// id : 29
/// request_id : "db1265f9-9bcc-4d43-ab88-706d080d50a0"
/// entity_type : "patient"
/// entity_id : 0
/// health_id : "mahesh1232_w@sbx"
/// is_primary : 0
/// status : "linked"
/// linked_on : "2024-12-20 09:56:49"
/// created_at : "2024-12-20T04:26:49.000000Z"
/// updated_at : "2024-12-20T04:26:49.000000Z"
/// deleted_at : null
/// hip_id : "IN2710001156_2"
/// added_by : 0
/// profile_share_id : null
/// access_token : "eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAwMTE1Nl8yIiwic3ViIjoibWFoZXNoMTIzMl93QHNieCIsImFiaGFOdW1iZXIiOm51bGwsImV4cCI6MTc1MDQzNjgwNywiaWF0IjoxNzM0NjY4ODA3LCJ0cmFuc2FjdGlvbklkIjoiOWViN2MwN2EtYjAxMC00OWEzLTk0MmMtNTI0MzBjNDA2ZGYwIiwiYWJoYUFkZHJlc3MiOiJtYWhlc2gxMjMyX3dAc2J4In0.BvzkpIWQTyV0HjbiLkgAM72V75N58FSNG1fGzamgRrzUokN3SZds5sbgrpYPOihKW3AKKFUnzPZyMt5w3ECIuN-jM088In8M_si6fuJIkk4V2MIq3_p8S1n90MrIRQopZh90dAKooziBNdpFGWvTEdwqZpLfc_RtXHrst0y0yaXtrJUZAJWFxrcu61Uc_8xFzJp1uCnRO6oTa5KWC1yUd8OrrrCziPJj6k0v6tHm3W-FxwAu9yMd2fj9LjHRlMBai4qRM300hlRJFK62TBul3lr0pavbjWTo1ZKqXtlVEVorL489W5_7-g5eku8FNYhHQzbo4v75NBxq4-nVvXkqBQ"
/// client_id : 1

class LinkGenerateToken {
  LinkGenerateToken({
      num? id, 
      String? requestId, 
      String? entityType, 
      num? entityId, 
      String? healthId, 
      num? isPrimary, 
      String? status, 
      String? linkedOn, 
      String? createdAt, 
      String? updatedAt, 
      dynamic deletedAt, 
      String? hipId, 
      num? addedBy, 
      dynamic profileShareId, 
      String? accessToken, 
      num? clientId,}){
    _id = id;
    _requestId = requestId;
    _entityType = entityType;
    _entityId = entityId;
    _healthId = healthId;
    _isPrimary = isPrimary;
    _status = status;
    _linkedOn = linkedOn;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _deletedAt = deletedAt;
    _hipId = hipId;
    _addedBy = addedBy;
    _profileShareId = profileShareId;
    _accessToken = accessToken;
    _clientId = clientId;
}

  LinkGenerateToken.fromJson(dynamic json) {
    _id = json['id'];
    _requestId = json['request_id'];
    _entityType = json['entity_type'];
    _entityId = json['entity_id'];
    _healthId = json['health_id'];
    _isPrimary = json['is_primary'];
    _status = json['status'];
    _linkedOn = json['linked_on'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _deletedAt = json['deleted_at'];
    _hipId = json['hip_id'];
    _addedBy = json['added_by'];
    _profileShareId = json['profile_share_id'];
    _accessToken = json['access_token'];
    _clientId = json['client_id'];
  }
  num? _id;
  String? _requestId;
  String? _entityType;
  num? _entityId;
  String? _healthId;
  num? _isPrimary;
  String? _status;
  String? _linkedOn;
  String? _createdAt;
  String? _updatedAt;
  dynamic _deletedAt;
  String? _hipId;
  num? _addedBy;
  dynamic _profileShareId;
  String? _accessToken;
  num? _clientId;
LinkGenerateToken copyWith({  num? id,
  String? requestId,
  String? entityType,
  num? entityId,
  String? healthId,
  num? isPrimary,
  String? status,
  String? linkedOn,
  String? createdAt,
  String? updatedAt,
  dynamic deletedAt,
  String? hipId,
  num? addedBy,
  dynamic profileShareId,
  String? accessToken,
  num? clientId,
}) => LinkGenerateToken(  id: id ?? _id,
  requestId: requestId ?? _requestId,
  entityType: entityType ?? _entityType,
  entityId: entityId ?? _entityId,
  healthId: healthId ?? _healthId,
  isPrimary: isPrimary ?? _isPrimary,
  status: status ?? _status,
  linkedOn: linkedOn ?? _linkedOn,
  createdAt: createdAt ?? _createdAt,
  updatedAt: updatedAt ?? _updatedAt,
  deletedAt: deletedAt ?? _deletedAt,
  hipId: hipId ?? _hipId,
  addedBy: addedBy ?? _addedBy,
  profileShareId: profileShareId ?? _profileShareId,
  accessToken: accessToken ?? _accessToken,
  clientId: clientId ?? _clientId,
);
  num? get id => _id;
  String? get requestId => _requestId;
  String? get entityType => _entityType;
  num? get entityId => _entityId;
  String? get healthId => _healthId;
  num? get isPrimary => _isPrimary;
  String? get status => _status;
  String? get linkedOn => _linkedOn;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  dynamic get deletedAt => _deletedAt;
  String? get hipId => _hipId;
  num? get addedBy => _addedBy;
  dynamic get profileShareId => _profileShareId;
  String? get accessToken => _accessToken;
  num? get clientId => _clientId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['request_id'] = _requestId;
    map['entity_type'] = _entityType;
    map['entity_id'] = _entityId;
    map['health_id'] = _healthId;
    map['is_primary'] = _isPrimary;
    map['status'] = _status;
    map['linked_on'] = _linkedOn;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['deleted_at'] = _deletedAt;
    map['hip_id'] = _hipId;
    map['added_by'] = _addedBy;
    map['profile_share_id'] = _profileShareId;
    map['access_token'] = _accessToken;
    map['client_id'] = _clientId;
    return map;
  }

}