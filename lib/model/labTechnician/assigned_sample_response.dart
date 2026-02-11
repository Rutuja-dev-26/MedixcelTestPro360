/// success : true
/// message : "Sample has been assigned successfully"
/// iSampleCollectionInstanceID : null

class AssignedsampleResponse {
  AssignedsampleResponse({
      bool? success, 
      String? message, 
      dynamic iSampleCollectionInstanceID,}){
    _success = success;
    _message = message;
    _iSampleCollectionInstanceID = iSampleCollectionInstanceID;
}

  AssignedsampleResponse.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _iSampleCollectionInstanceID = json['iSampleCollectionInstanceID'];
  }
  bool? _success;
  String? _message;
  dynamic _iSampleCollectionInstanceID;
AssignedsampleResponse copyWith({  bool? success,
  String? message,
  dynamic iSampleCollectionInstanceID,
}) => AssignedsampleResponse(  success: success ?? _success,
  message: message ?? _message,
  iSampleCollectionInstanceID: iSampleCollectionInstanceID ?? _iSampleCollectionInstanceID,
);
  bool? get success => _success;
  String? get message => _message;
  dynamic get iSampleCollectionInstanceID => _iSampleCollectionInstanceID;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    map['iSampleCollectionInstanceID'] = _iSampleCollectionInstanceID;
    return map;
  }

}