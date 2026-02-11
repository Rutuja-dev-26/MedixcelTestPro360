/// current_page : 1
/// from : 1
/// to : 10
/// last_page : 14
/// per_page : 10
/// total : 139
/// data : [{"schedule_id":"2436","schedule_date":"2025-02-01","schedule_time":"12:58:53","iTestID":"275","sTestName":"Differential leukocyte count","sStatus":"Workorder Registration","iStatusID":"1","oPatient":{"iPatientID":"1993","sPatientName":"nisha test","sPatientNo":"P10000605","iAge":"30","sGender":"Female","sDOB":"1994-02-16","sMobile":"6532142536","sEmail":"","sAddress":"","sCity":"","sState":"","sCountry":"","sPincode":""},"req_status":"0"},{"schedule_id":"2435","schedule_date":"2025-02-01","schedule_time":"12:56:45","iTestID":"275","sTestName":"Differential leukocyte count","sStatus":"Workorder Registration","iStatusID":"1","oPatient":{"iPatientID":"1992","sPatientName":"neha test1","sPatientNo":"P10000604","iAge":"22","sGender":"Female","sDOB":"2003-02-01","sMobile":"9085741245","sEmail":"","sAddress":"","sCity":"","sState":"","sCountry":"","sPincode":""},"req_status":"0"},{"schedule_id":"2342","schedule_date":"2025-01-29","schedule_time":"15:46:47","iTestID":"273","sTestName":"Total WBC count ","sStatus":"Workorder Registration","iStatusID":"1","oPatient":{"iPatientID":"521","sPatientName":"Rahul Ghumatkar","sPatientNo":"P10000229","iAge":"24","sGender":"Male","sDOB":"2000-02-01","sMobile":"","sEmail":"","sAddress":"","sCity":"","sState":"","sCountry":"","sPincode":""},"req_status":"0"}]

class WorkorderAssignToPhlebotomists {
  WorkorderAssignToPhlebotomists({
    num? currentPage,
    num? from,
    num? to,
    num? lastPage,
    num? perPage,
    num? total,
    List<Data>? data,}){
    _currentPage = currentPage;
    _from = from;
    _to = to;
    _lastPage = lastPage;
    _perPage = perPage;
    _total = total;
    _data = data;
  }

  WorkorderAssignToPhlebotomists.fromJson(dynamic json) {
    _currentPage = json['current_page'];
    _from = json['from'];
    _to = json['to'];
    _lastPage = json['last_page'];
    _perPage = json['per_page'];
    _total = json['total'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Data.fromJson(v));
      });
    }
  }
  num? _currentPage;
  num? _from;
  num? _to;
  num? _lastPage;
  num? _perPage;
  num? _total;
  List<Data>? _data;
  WorkorderAssignToPhlebotomists copyWith({  num? currentPage,
    num? from,
    num? to,
    num? lastPage,
    num? perPage,
    num? total,
    List<Data>? data,
  }) => WorkorderAssignToPhlebotomists(  currentPage: currentPage ?? _currentPage,
    from: from ?? _from,
    to: to ?? _to,
    lastPage: lastPage ?? _lastPage,
    perPage: perPage ?? _perPage,
    total: total ?? _total,
    data: data ?? _data,
  );
  num? get currentPage => _currentPage;
  num? get from => _from;
  num? get to => _to;
  num? get lastPage => _lastPage;
  num? get perPage => _perPage;
  num? get total => _total;
  List<Data>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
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

/// schedule_id : "2436"
/// schedule_date : "2025-02-01"
/// schedule_time : "12:58:53"
/// iTestID : "275"
/// sTestName : "Differential leukocyte count"
/// sStatus : "Workorder Registration"
/// iStatusID : "1"
/// oPatient : {"iPatientID":"1993","sPatientName":"nisha test","sPatientNo":"P10000605","iAge":"30","sGender":"Female","sDOB":"1994-02-16","sMobile":"6532142536","sEmail":"","sAddress":"","sCity":"","sState":"","sCountry":"","sPincode":""}
/// req_status : "0"

class Data {
  Data({
    String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    String? iTestID,
    String? sTestName,
    String? sStatus,
    String? iStatusID,
    OPatient? oPatient,
    String? reqStatus,}){
    _scheduleId = scheduleId;
    _scheduleDate = scheduleDate;
    _scheduleTime = scheduleTime;
    _iTestID = iTestID;
    _sTestName = sTestName;
    _sStatus = sStatus;
    _iStatusID = iStatusID;
    _oPatient = oPatient;
    _reqStatus = reqStatus;
  }

  Data.fromJson(dynamic json) {
    _scheduleId = json['schedule_id'];
    _scheduleDate = json['schedule_date'];
    _scheduleTime = json['schedule_time'];
    _iTestID = json['iTestID'];
    _sTestName = json['sTestName'];
    _sStatus = json['sStatus'];
    _iStatusID = json['iStatusID'];
    _oPatient = json['oPatient'] != null ? OPatient.fromJson(json['oPatient']) : null;
    _reqStatus = json['req_status'];
  }
  String? _scheduleId;
  String? _scheduleDate;
  String? _scheduleTime;
  String? _iTestID;
  String? _sTestName;
  String? _sStatus;
  String? _iStatusID;
  OPatient? _oPatient;
  String? _reqStatus;
  Data copyWith({  String? scheduleId,
    String? scheduleDate,
    String? scheduleTime,
    String? iTestID,
    String? sTestName,
    String? sStatus,
    String? iStatusID,
    OPatient? oPatient,
    String? reqStatus,
  }) => Data(  scheduleId: scheduleId ?? _scheduleId,
    scheduleDate: scheduleDate ?? _scheduleDate,
    scheduleTime: scheduleTime ?? _scheduleTime,
    iTestID: iTestID ?? _iTestID,
    sTestName: sTestName ?? _sTestName,
    sStatus: sStatus ?? _sStatus,
    iStatusID: iStatusID ?? _iStatusID,
    oPatient: oPatient ?? _oPatient,
    reqStatus: reqStatus ?? _reqStatus,
  );

  set reqStatus(String? value) {
    _reqStatus = value;
  }

  String? get scheduleId => _scheduleId;
  String? get scheduleDate => _scheduleDate;
  String? get scheduleTime => _scheduleTime;
  String? get iTestID => _iTestID;
  String? get sTestName => _sTestName;
  String? get sStatus => _sStatus;
  String? get iStatusID => _iStatusID;
  OPatient? get oPatient => _oPatient;
  String? get reqStatus => _reqStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['schedule_id'] = _scheduleId;
    map['schedule_date'] = _scheduleDate;
    map['schedule_time'] = _scheduleTime;
    map['iTestID'] = _iTestID;
    map['sTestName'] = _sTestName;
    map['sStatus'] = _sStatus;
    map['iStatusID'] = _iStatusID;
    if (_oPatient != null) {
      map['oPatient'] = _oPatient?.toJson();
    }
    map['req_status'] = _reqStatus;
    return map;
  }

}

/// iPatientID : "1993"
/// sPatientName : "nisha test"
/// sPatientNo : "P10000605"
/// iAge : "30"
/// sGender : "Female"
/// sDOB : "1994-02-16"
/// sMobile : "6532142536"
/// sEmail : ""
/// sAddress : ""
/// sCity : ""
/// sState : ""
/// sCountry : ""
/// sPincode : ""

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