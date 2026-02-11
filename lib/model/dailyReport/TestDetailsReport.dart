/// success : true
/// data : [{"iTestID":"273","iTestName":"Total WBC count ","iProfileID":"0","sProfileName":"","iTotalCount":"1","iTotalAmount":500},{"iTestID":"276","iTestName":"Bleeding time (BT) & Clotting Time (CT)","iProfileID":"0","sProfileName":"","iTotalCount":"1","iTotalAmount":0},{"iTestID":"298","iTestName":"Lipid profile","iProfileID":"0","sProfileName":"","iTotalCount":"1","iTotalAmount":500},{"iTestID":"304","iTestName":"Kidney Function test (KFT)","iProfileID":"0","sProfileName":"","iTotalCount":"1","iTotalAmount":3000},{"iTestID":"313","iTestName":"Liver Function Test (LFT)","iProfileID":"0","sProfileName":"","iTotalCount":"1","iTotalAmount":1000},{"iTestID":"0","iTestName":"","iProfileID":"2","sProfileName":"Combo Profile deparment wise","iTotalCount":"6","iTotalAmount":18000},{"iTestID":"0","iTestName":"","iProfileID":"1","sProfileName":"SIngle verification profile","iTotalCount":"1","iTotalAmount":4000},{"iTestID":"0","iTestName":"","iProfileID":"17","sProfileName":"Profile For Bhagyesh","iTotalCount":"1","iTotalAmount":500}]

class TestDetailsReport {
  TestDetailsReport({
      bool? success, 
      List<DataReport>? data,}){
    _success = success;
    _data = data;
}

  TestDetailsReport.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataReport.fromJson(v));
      });
    }
  }
  bool? _success;
  List<DataReport>? _data;
TestDetailsReport copyWith({  bool? success,
  List<DataReport>? data,
}) => TestDetailsReport(  success: success ?? _success,
  data: data ?? _data,
);
  bool? get success => _success;
  List<DataReport>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iTestID : "273"
/// iTestName : "Total WBC count "
/// iProfileID : "0"
/// sProfileName : ""
/// iTotalCount : "1"
/// iTotalAmount : 500

class DataReport {
  DataReport({
      String? iTestID, 
      String? iTestName, 
      String? iProfileID, 
      String? sProfileName, 
      String? iTotalCount, 
      num? iTotalAmount,}){
    _iTestID = iTestID;
    _iTestName = iTestName;
    _iProfileID = iProfileID;
    _sProfileName = sProfileName;
    _iTotalCount = iTotalCount;
    _iTotalAmount = iTotalAmount;
}

  DataReport.fromJson(dynamic json) {
    _iTestID = json['iTestID'];
    _iTestName = json['iTestName'];
    _iProfileID = json['iProfileID'];
    _sProfileName = json['sProfileName'];
    _iTotalCount = json['iTotalCount'];
    _iTotalAmount = json['iTotalAmount'];
  }
  String? _iTestID;
  String? _iTestName;
  String? _iProfileID;
  String? _sProfileName;
  String? _iTotalCount;
  num? _iTotalAmount;
  DataReport copyWith({  String? iTestID,
  String? iTestName,
  String? iProfileID,
  String? sProfileName,
  String? iTotalCount,
  num? iTotalAmount,
}) => DataReport(  iTestID: iTestID ?? _iTestID,
  iTestName: iTestName ?? _iTestName,
  iProfileID: iProfileID ?? _iProfileID,
  sProfileName: sProfileName ?? _sProfileName,
  iTotalCount: iTotalCount ?? _iTotalCount,
  iTotalAmount: iTotalAmount ?? _iTotalAmount,
);
  String? get iTestID => _iTestID;
  String? get iTestName => _iTestName;
  String? get iProfileID => _iProfileID;
  String? get sProfileName => _sProfileName;
  String? get iTotalCount => _iTotalCount;
  num? get iTotalAmount => _iTotalAmount;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iTestID'] = _iTestID;
    map['iTestName'] = _iTestName;
    map['iProfileID'] = _iProfileID;
    map['sProfileName'] = _sProfileName;
    map['iTotalCount'] = _iTotalCount;
    map['iTotalAmount'] = _iTotalAmount;
    return map;
  }

}