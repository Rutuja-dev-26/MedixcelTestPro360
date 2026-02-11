
class PatientHistoryDetails {
  PatientHistoryDetails({
    bool? success,
    List<Data>? data,
    num? recordsTotal,}){
    _success = success;
    _data = data;
    _recordsTotal = recordsTotal;
  }

  PatientHistoryDetails.fromJson(dynamic json) {
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Data.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  bool? _success;
  List<Data>? _data;
  num? _recordsTotal;
  PatientHistoryDetails copyWith({  bool? success,
    List<Data>? data,
    num? recordsTotal,
  }) => PatientHistoryDetails(  success: success ?? _success,
    data: data ?? _data,
    recordsTotal: recordsTotal ?? _recordsTotal,
  );
  bool? get success => _success;
  List<Data>? get data => _data;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }

}

class Data {
  Data({
    String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    OPatient? oPatient,
    List<OTestData>? oTestData,}){
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
    _scheduleTime = scheduleTime;
    _oPatient = oPatient;
    _oTestData = oTestData;
  }

  Data.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _scheduleTime = json['schedule_time'];
    _oPatient = json['oPatient'] != null ? OPatient.fromJson(json['oPatient']) : null;
    if (json['oTestData'] != null) {
      _oTestData = [];
      json['oTestData'].forEach((v) {
        _oTestData?.add(OTestData.fromJson(v));
      });
    }
  }
  String? _scheduleId;
  String? _scheduleDate;
  String? _scheduleTime;
  OPatient? _oPatient;
  List<OTestData>? _oTestData;
  Data copyWith({  String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    OPatient? oPatient,
    List<OTestData>? oTestData,
  }) => Data(  scheduleId: scheduleId ?? _scheduleId,
    scheduleDate: scheduleDate ?? _scheduleDate,
    scheduleTime: scheduleTime ?? _scheduleTime,
    oPatient: oPatient ?? _oPatient,
    oTestData: oTestData ?? _oTestData,
  );
  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
  String? get scheduleTime => _scheduleTime;
  OPatient? get oPatient => _oPatient;
  List<OTestData>? get oTestData => _oTestData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
    map['schedule_time'] = _scheduleTime;
    if (_oPatient != null) {
      map['oPatient'] = _oPatient?.toJson();
    }
    if (_oTestData != null) {
      map['oTestData'] = _oTestData?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class OTestData {
  OTestData({
    String? iTestID,
    dynamic sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    String? iStatusID,
    List<OSampleData>? oSampleData,}){
    _iTestID = iTestID;
    _sTestCode = sTestCode;
    _sTestName = sTestName;
    _sTestNo = sTestNo;
    _sStatus = sStatus;
    _iStatusID = iStatusID;
    _oSampleData = oSampleData;
  }

  OTestData.fromJson(dynamic json) {
    _iTestID = json['iTestID'];
    _sTestCode = json['sTestCode'];
    _sTestName = json['sTestName'];
    _sTestNo = json['sTestNo'];
    _sStatus = json['sStatus'];
    _iStatusID = json['iStatusID'];
    if (json['oSampleData'] != null) {
      _oSampleData = [];
      json['oSampleData'].forEach((v) {
        _oSampleData?.add(OSampleData.fromJson(v));
      });
    }
  }
  String? _iTestID;
  dynamic _sTestCode;
  String? _sTestName;
  String? _sTestNo;
  String? _sStatus;
  String? _iStatusID;
  List<OSampleData>? _oSampleData;
  OTestData copyWith({  String? iTestID,
    dynamic sTestCode,
    String? sTestName,
    String? sTestNo,
    String? sStatus,
    String? iStatusID,
    List<OSampleData>? oSampleData,
  }) => OTestData(  iTestID: iTestID ?? _iTestID,
    sTestCode: sTestCode ?? _sTestCode,
    sTestName: sTestName ?? _sTestName,
    sTestNo: sTestNo ?? _sTestNo,
    sStatus: sStatus ?? _sStatus,
    iStatusID: iStatusID ?? _iStatusID,
    oSampleData: oSampleData ?? _oSampleData,
  );
  String? get iTestID => _iTestID;
  dynamic get sTestCode => _sTestCode;
  String? get sTestName => _sTestName;
  String? get sTestNo => _sTestNo;
  String? get sStatus => _sStatus;
  String? get iStatusID => _iStatusID;
  List<OSampleData>? get oSampleData => _oSampleData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iTestID'] = _iTestID;
    map['sTestCode'] = _sTestCode;
    map['sTestName'] = _sTestName;
    map['sTestNo'] = _sTestNo;
    map['sStatus'] = _sStatus;
    map['iStatusID'] = _iStatusID;
    if (_oSampleData != null) {
      map['oSampleData'] = _oSampleData?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class OSampleData {
  OSampleData({
    String? iSampleTypeID,
    String? iTestID,
    String? sTestName,
    String? sSampleType,
    String? iSampleCollectionInstanceID,
    String? iSampleRequestID,
    String? iSampleNo,
    String? dCollectionDatetime,
    String? sSampleCollectedAt,
    List<ASamplesImages>? aSamplesImages,
    String? bIsCollected,
    String? sExternalSampleNo,
    String? sCollectedByName,
  }){
    _iSampleTypeID = iSampleTypeID;
    _iTestID = iTestID;
    _sTestName = sTestName;
    _sSampleType = sSampleType;
    _iSampleCollectionInstanceID = iSampleCollectionInstanceID;
    _iSampleRequestID = iSampleRequestID;
    _iSampleNo = iSampleNo;
    _dCollectionDatetime = dCollectionDatetime;
    _sSampleCollectedAt = sSampleCollectedAt;
    _aSamplesImages = aSamplesImages;
    _bIsCollected = bIsCollected;
    _sExternalSampleNo=sExternalSampleNo;
    _sCollectedByName=sCollectedByName;
  }

  OSampleData.fromJson(dynamic json) {
    _iSampleTypeID = json['iSampleTypeID'];
    _iTestID = json['iTestID'];
    _sTestName = json['sTestName'];
    _sSampleType = json['sSampleType'];
    _iSampleCollectionInstanceID = json['iSampleCollectionInstanceID'];
    _iSampleRequestID = json['iSampleRequestID'];
    _iSampleNo = json['iSampleNo'];
    _dCollectionDatetime = json['dCollectionDatetime'];
    _sSampleCollectedAt = json['sSampleCollectedAt'];
    if (json['aSamplesImages'] != null) {
      _aSamplesImages = [];
      json['aSamplesImages'].forEach((v) {
        _aSamplesImages?.add(ASamplesImages.fromJson(v));
      });
    }
    _bIsCollected = json['bIsCollected'];
    _sExternalSampleNo=json['sExternalSampleNo'];
    _sCollectedByName=json['sCollectedByName'];
  }
  String? _iSampleTypeID;
  String? _iTestID;
  String? _sTestName;
  String? _sSampleType;
  String? _iSampleCollectionInstanceID;
  String? _iSampleRequestID;
  String? _iSampleNo;
  String? _dCollectionDatetime;
  String? _sSampleCollectedAt;
  List<ASamplesImages>? _aSamplesImages;
  String? _bIsCollected;
  String? _sExternalSampleNo;
  String? _sCollectedByName;
  OSampleData copyWith({  String? iSampleTypeID,
    String? iTestID,
    String? sTestName,
    String? sSampleType,
    String? iSampleCollectionInstanceID,
    String? iSampleRequestID,
    String? iSampleNo,
    String? dCollectionDatetime,
    String? sSampleCollectedAt,
    List<ASamplesImages>? aSamplesImages,
    String? bIsCollected,
    String? sExternalSampleNo,
    String? sCollectedByName,
  }) => OSampleData(  iSampleTypeID: iSampleTypeID ?? _iSampleTypeID,
    iTestID: iTestID ?? _iTestID,
    sTestName: sTestName ?? _sTestName,
    sSampleType: sSampleType ?? _sSampleType,
    iSampleCollectionInstanceID: iSampleCollectionInstanceID ?? _iSampleCollectionInstanceID,
    iSampleRequestID: iSampleRequestID ?? _iSampleRequestID,
    iSampleNo: iSampleNo ?? _iSampleNo,
    dCollectionDatetime: dCollectionDatetime ?? _dCollectionDatetime,
    sSampleCollectedAt: sSampleCollectedAt ?? _sSampleCollectedAt,
    aSamplesImages: aSamplesImages ?? _aSamplesImages,
    bIsCollected: bIsCollected ?? _bIsCollected,
    sExternalSampleNo: sExternalSampleNo ?? _sExternalSampleNo,
    sCollectedByName: sCollectedByName ?? _sCollectedByName,
  );
  String? get iSampleTypeID => _iSampleTypeID;
  String? get iTestID => _iTestID;
  String? get sTestName => _sTestName;
  String? get sSampleType => _sSampleType;
  String? get iSampleCollectionInstanceID => _iSampleCollectionInstanceID;
  String? get iSampleRequestID => _iSampleRequestID;
  String? get iSampleNo => _iSampleNo;
  String? get dCollectionDatetime => _dCollectionDatetime;
  String? get sSampleCollectedAt => _sSampleCollectedAt;
  List<ASamplesImages>? get aSamplesImages => _aSamplesImages;
  String? get bIsCollected => _bIsCollected;
  String? get sExternalSampleNo => _sExternalSampleNo;
  String? get sCollectedByName => _sCollectedByName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iSampleTypeID'] = _iSampleTypeID;
    map['iTestID'] = _iTestID;
    map['sTestName'] = _sTestName;
    map['sSampleType'] = _sSampleType;
    map['iSampleCollectionInstanceID'] = _iSampleCollectionInstanceID;
    map['iSampleRequestID'] = _iSampleRequestID;
    map['iSampleNo'] = _iSampleNo;
    map['dCollectionDatetime'] = _dCollectionDatetime;
    map['sSampleCollectedAt'] = _sSampleCollectedAt;
    if (_aSamplesImages != null) {
      map['aSamplesImages'] = _aSamplesImages?.map((v) => v.toJson()).toList();
    }
    map['bIsCollected'] = _bIsCollected;
    map['sExternalSampleNo']=_sExternalSampleNo;
    map['sCollectedByName']=_sCollectedByName;
    return map;
  }

}

class ASamplesImages {
  ASamplesImages({
    String? sFileName,
    String? url,}){
    _sFileName = sFileName;
    _url = url;
  }

  ASamplesImages.fromJson(dynamic json) {
    _sFileName = json['sFileName'];
    _url = json['url'];
  }
  String? _sFileName;
  String? _url;
  ASamplesImages copyWith({  String? sFileName,
    String? url,
  }) => ASamplesImages(  sFileName: sFileName ?? _sFileName,
    url: url ?? _url,
  );
  String? get sFileName => _sFileName;
  String? get url => _url;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['sFileName'] = _sFileName;
    map['url'] = _url;
    return map;
  }

}

class OPatient {
  OPatient({
    String? iPatientID,
    String? sPatientName,
    String? sPatientNo,
    String? iAge,
    String? sGender,
    String? sDOB,
    String? sMobile,
    String? sEmail,
    String? sAddress,
    String? sCity,
    String? sState,
    String? sCountry,
    String? sPincode,}){
    _iPatientID = iPatientID;
    _sPatientName = sPatientName;
    _sPatientNo = sPatientNo;
    _iAge = iAge;
    _sGender = sGender;
    _sDOB = sDOB;
    _sMobile = sMobile;
    _sEmail = sEmail;
    _sAddress = sAddress;
    _sCity = sCity;
    _sState = sState;
    _sCountry = sCountry;
    _sPincode = sPincode;
  }

  OPatient.fromJson(dynamic json) {
    _iPatientID = json['iPatientID'];
    _sPatientName = json['sPatientName'];
    _sPatientNo = json['sPatientNo'];
    _iAge = json['iAge'];
    _sGender = json['sGender'];
    _sDOB = json['sDOB'];
    _sMobile = json['sMobile'];
    _sEmail = json['sEmail'];
    _sAddress = json['sAddress'];
    _sCity = json['sCity'];
    _sState = json['sState'];
    _sCountry = json['sCountry'];
    _sPincode = json['sPincode'];
  }
  String? _iPatientID;
  String? _sPatientName;
  String? _sPatientNo;
  String? _iAge;
  String? _sGender;
  String? _sDOB;
  String? _sMobile;
  String? _sEmail;
  String? _sAddress;
  String? _sCity;
  String? _sState;
  String? _sCountry;
  String? _sPincode;
  OPatient copyWith({  String? iPatientID,
    String? sPatientName,
    String? sPatientNo,
    String? iAge,
    String? sGender,
    String? sDOB,
    String? sMobile,
    String? sEmail,
    String? sAddress,
    String? sCity,
    String? sState,
    String? sCountry,
    String? sPincode,
  }) => OPatient(  iPatientID: iPatientID ?? _iPatientID,
    sPatientName: sPatientName ?? _sPatientName,
    sPatientNo: sPatientNo ?? _sPatientNo,
    iAge: iAge ?? _iAge,
    sGender: sGender ?? _sGender,
    sDOB: sDOB ?? _sDOB,
    sMobile: sMobile ?? _sMobile,
    sEmail: sEmail ?? _sEmail,
    sAddress: sAddress ?? _sAddress,
    sCity: sCity ?? _sCity,
    sState: sState ?? _sState,
    sCountry: sCountry ?? _sCountry,
    sPincode: sPincode ?? _sPincode,
  );
  String? get iPatientID => _iPatientID;
  String? get sPatientName => _sPatientName;
  String? get sPatientNo => _sPatientNo;
  String? get iAge => _iAge;
  String? get sGender => _sGender;
  String? get sDOB => _sDOB;
  String? get sMobile => _sMobile;
  String? get sEmail => _sEmail;
  String? get sAddress => _sAddress;
  String? get sCity => _sCity;
  String? get sState => _sState;
  String? get sCountry => _sCountry;
  String? get sPincode => _sPincode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iPatientID'] = _iPatientID;
    map['sPatientName'] = _sPatientName;
    map['sPatientNo'] = _sPatientNo;
    map['iAge'] = _iAge;
    map['sGender'] = _sGender;
    map['sDOB'] = _sDOB;
    map['sMobile'] = _sMobile;
    map['sEmail'] = _sEmail;
    map['sAddress'] = _sAddress;
    map['sCity'] = _sCity;
    map['sState'] = _sState;
    map['sCountry'] = _sCountry;
    map['sPincode'] = _sPincode;
    return map;
  }

}