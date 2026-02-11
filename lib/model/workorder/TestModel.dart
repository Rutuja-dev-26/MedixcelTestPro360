/// success : true
/// current_page : 1
/// from : 1
/// to : 10
/// last_page : 12
/// per_page : 10
/// total : 111
/// data : [{"iServiceID":"156","sServiceName":"Antibody  to HCV (Rapid)","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0161","sSuperServiceType":"Pathology"},{"iServiceID":"53","sServiceName":"Blood culture (aerobic)","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"2000","iInternalCode":"PT0053","sSuperServiceType":"Pathology"},{"iServiceID":"56","sServiceName":"Fluid Culture (BAL/ Ascitic/Synovial))","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0056","sSuperServiceType":"Pathology"},{"iServiceID":"62","sServiceName":"Fungal Culture","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0062","sSuperServiceType":"Pathology"},{"iServiceID":"60","sServiceName":"Gram Stain","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0060","sSuperServiceType":"Pathology"},{"iServiceID":"154","sServiceName":"Hepatitis B (HBV) Viral Load By RealTime PCR (Quant.)","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0159","sSuperServiceType":"Pathology"},{"iServiceID":"155","sServiceName":"Hepatitis B Surface Antigen (HBsAg),Rapid Card","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0160","sSuperServiceType":"Pathology"},{"iServiceID":"61","sServiceName":"KOH Mount/Fungal Scraping","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0061","sSuperServiceType":"Pathology"},{"iServiceID":"63","sServiceName":"Mantoux test","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0063","sSuperServiceType":"Pathology"},{"iServiceID":"66","sServiceName":"Prostate massage with cst","iServiceTypeID":"3","sServiceType":"Microbiology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"0","iInternalCode":"PT0066","sSuperServiceType":"Pathology"}]

class TestModel {
  TestModel({
    bool? success,
    num? currentPage,
    num? from,
    num? to,
    num? lastPage,
    num? perPage,
    num? total,
    List<DataTest>? data,}){
    _success = success;
    _currentPage = currentPage;
    _from = from;
    _to = to;
    _lastPage = lastPage;
    _perPage = perPage;
    _total = total;
    _data = data;
  }

  TestModel.fromJson(dynamic json) {
    _success = json['success'];
    _currentPage = json['current_page'];
    _from = json['from'];
    _to = json['to'];
    _lastPage = json['last_page'];
    _perPage = json['per_page'];
    _total = json['total'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataTest.fromJson(v));
      });
    }
  }
  bool? _success;
  num? _currentPage;
  num? _from;
  num? _to;
  num? _lastPage;
  num? _perPage;
  num? _total;
  List<DataTest>? _data;
  TestModel copyWith({  bool? success,
    num? currentPage,
    num? from,
    num? to,
    num? lastPage,
    num? perPage,
    num? total,
    List<DataTest>? data,
  }) => TestModel(  success: success ?? _success,
    currentPage: currentPage ?? _currentPage,
    from: from ?? _from,
    to: to ?? _to,
    lastPage: lastPage ?? _lastPage,
    perPage: perPage ?? _perPage,
    total: total ?? _total,
    data: data ?? _data,
  );
  bool? get success => _success;
  num? get currentPage => _currentPage;
  num? get from => _from;
  num? get to => _to;
  num? get lastPage => _lastPage;
  num? get perPage => _perPage;
  num? get total => _total;
  List<DataTest>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['current_page'] = _currentPage;
    map['from'] = _from;
    map['to'] = _to;
    map['last_page'] = _lastPage;
    map['per_page'] = _perPage;
    map['total'] = _total;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// iServiceID : "156"
/// sServiceName : "Antibody  to HCV (Rapid)"
/// iServiceTypeID : "3"
/// sServiceType : "Microbiology"
/// iSuperServiceTypeID : "1"
/// bSignatureRequired : "1"
/// bStatus : "1"
/// iRate : "0"
/// iInternalCode : "PT0161"
/// sSuperServiceType : "Pathology"

class DataTest {
  DataTest({
    String? iServiceID,
    String? sServiceName,
    String? iServiceTypeID,
    String? sServiceType,
    String? iSuperServiceTypeID,
    String? bSignatureRequired,
    String? bStatus,
    String? iRate,
    String? iInternalCode,
    String? sSuperServiceType,}){
    _iServiceID = iServiceID;
    _sServiceName = sServiceName;
    _iServiceTypeID = iServiceTypeID;
    _sServiceType = sServiceType;
    _iSuperServiceTypeID = iSuperServiceTypeID;
    _bSignatureRequired = bSignatureRequired;
    _bStatus = bStatus;
    _iRate = iRate;
    _iInternalCode = iInternalCode;
    _sSuperServiceType = sSuperServiceType;
  }

  DataTest.fromJson(dynamic json) {
    _iServiceID = json['iServiceID'];
    _sServiceName = json['sServiceName'];
    _iServiceTypeID = json['iServiceTypeID'];
    _sServiceType = json['sServiceType'];
    _iSuperServiceTypeID = json['iSuperServiceTypeID'];
    _bSignatureRequired = json['bSignatureRequired'];
    _bStatus = json['bStatus'];
    _iRate = json['iRate'];
    _iInternalCode = json['iInternalCode'];
    _sSuperServiceType = json['sSuperServiceType'];
  }
  String? _iServiceID;
  String? _sServiceName;
  String? _iServiceTypeID;
  String? _sServiceType;
  String? _iSuperServiceTypeID;
  String? _bSignatureRequired;
  String? _bStatus;
  String? _iRate;
  String? _iInternalCode;
  String? _sSuperServiceType;
  DataTest copyWith({  String? iServiceID,
    String? sServiceName,
    String? iServiceTypeID,
    String? sServiceType,
    String? iSuperServiceTypeID,
    String? bSignatureRequired,
    String? bStatus,
    String? iRate,
    String? iInternalCode,
    String? sSuperServiceType,
  }) => DataTest(  iServiceID: iServiceID ?? _iServiceID,
    sServiceName: sServiceName ?? _sServiceName,
    iServiceTypeID: iServiceTypeID ?? _iServiceTypeID,
    sServiceType: sServiceType ?? _sServiceType,
    iSuperServiceTypeID: iSuperServiceTypeID ?? _iSuperServiceTypeID,
    bSignatureRequired: bSignatureRequired ?? _bSignatureRequired,
    bStatus: bStatus ?? _bStatus,
    iRate: iRate ?? _iRate,
    iInternalCode: iInternalCode ?? _iInternalCode,
    sSuperServiceType: sSuperServiceType ?? _sSuperServiceType,
  );
  String? get iServiceID => _iServiceID;
  String? get sServiceName => _sServiceName;
  String? get iServiceTypeID => _iServiceTypeID;
  String? get sServiceType => _sServiceType;
  String? get iSuperServiceTypeID => _iSuperServiceTypeID;
  String? get bSignatureRequired => _bSignatureRequired;
  String? get bStatus => _bStatus;
  String? get iRate => _iRate;
  String? get iInternalCode => _iInternalCode;
  String? get sSuperServiceType => _sSuperServiceType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iServiceID'] = _iServiceID;
    map['sServiceName'] = _sServiceName;
    map['iServiceTypeID'] = _iServiceTypeID;
    map['sServiceType'] = _sServiceType;
    map['iSuperServiceTypeID'] = _iSuperServiceTypeID;
    map['bSignatureRequired'] = _bSignatureRequired;
    map['bStatus'] = _bStatus;
    map['iRate'] = _iRate;
    map['iInternalCode'] = _iInternalCode;
    map['sSuperServiceType'] = _sSuperServiceType;
    return map;
  }

}