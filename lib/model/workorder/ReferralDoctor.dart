/// success : true
/// current_page : 1
/// from : 1
/// to : 7
/// last_page : 1
/// per_page : 10
/// total : 7
/// data : [{"iReferralID":"14","sReferralTitle":"Dr","sReferralName":"Bhagyesh Jawanjal","sReferralFname":"Bhagyesh","sReferralMname":"","sReferralLname":"Jawanjal","sReferralEmail":"","sReferralMobile":"8793115804","sReferralAddress":"","sReferralDegree":"MBBS"},{"iReferralID":"16","sReferralTitle":"Dr","sReferralName":"suman singh","sReferralFname":"suman","sReferralMname":"","sReferralLname":"singh","sReferralEmail":"suman@gmail.com","sReferralMobile":"897678989","sReferralAddress":"pune","sReferralDegree":"MBBS"},{"iReferralID":"17","sReferralTitle":"Dr","sReferralName":"deepak singh","sReferralFname":"deepak","sReferralMname":"","sReferralLname":"singh","sReferralEmail":"deepak@gmail.com","sReferralMobile":"9876789090","sReferralAddress":"pune","sReferralDegree":"MBBS"},{"iReferralID":"18","sReferralTitle":"Dr","sReferralName":"sunita singh","sReferralFname":"sunita","sReferralMname":"","sReferralLname":"singh","sReferralEmail":"sunita@gmail.com","sReferralMobile":"6789890909","sReferralAddress":"pune","sReferralDegree":"MBBS"},{"iReferralID":"19","sReferralTitle":"Dr","sReferralName":"Amit Gupta","sReferralFname":"Amit","sReferralMname":"","sReferralLname":"Gupta","sReferralEmail":"","sReferralMobile":"","sReferralAddress":"","sReferralDegree":""},{"iReferralID":"20","sReferralTitle":"Dr","sReferralName":"Shreehan Bankar","sReferralFname":"Shreehan","sReferralMname":"","sReferralLname":"Bankar","sReferralEmail":"shreehan@mailinator.com","sReferralMobile":"8765456444","sReferralAddress":"A/P, Viman Nagar","sReferralDegree":"PHD,MBBS"},{"iReferralID":"23","sReferralTitle":"Dr","sReferralName":"Niranjan Kate","sReferralFname":"Niranjan","sReferralMname":"","sReferralLname":"Kate","sReferralEmail":"niranjan@mailinator.com","sReferralMobile":"8765456444","sReferralAddress":"A/P, Viman Nagar","sReferralDegree":""}]

class ReferralDoctor {
  ReferralDoctor({
      bool? success, 
      num? currentPage, 
      num? from, 
      num? to, 
      num? lastPage, 
      num? perPage, 
      num? total, 
      List<Data>? data,}){
    _success = success;
    _currentPage = currentPage;
    _from = from;
    _to = to;
    _lastPage = lastPage;
    _perPage = perPage;
    _total = total;
    _data = data;
}

  ReferralDoctor.fromJson(dynamic json) {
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
        _data?.add(Data.fromJson(v));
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
  List<Data>? _data;
ReferralDoctor copyWith({  bool? success,
  num? currentPage,
  num? from,
  num? to,
  num? lastPage,
  num? perPage,
  num? total,
  List<Data>? data,
}) => ReferralDoctor(  success: success ?? _success,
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
  List<Data>? get data => _data;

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

/// iReferralID : "14"
/// sReferralTitle : "Dr"
/// sReferralName : "Bhagyesh Jawanjal"
/// sReferralFname : "Bhagyesh"
/// sReferralMname : ""
/// sReferralLname : "Jawanjal"
/// sReferralEmail : ""
/// sReferralMobile : "8793115804"
/// sReferralAddress : ""
/// sReferralDegree : "MBBS"

class Data {
  Data({
      String? iReferralID, 
      String? sReferralTitle, 
      String? sReferralName, 
      String? sReferralFname, 
      String? sReferralMname, 
      String? sReferralLname, 
      String? sReferralEmail, 
      String? sReferralMobile, 
      String? sReferralAddress, 
      String? sReferralDegree,}){
    _iReferralID = iReferralID;
    _sReferralTitle = sReferralTitle;
    _sReferralName = sReferralName;
    _sReferralFname = sReferralFname;
    _sReferralMname = sReferralMname;
    _sReferralLname = sReferralLname;
    _sReferralEmail = sReferralEmail;
    _sReferralMobile = sReferralMobile;
    _sReferralAddress = sReferralAddress;
    _sReferralDegree = sReferralDegree;
}

  Data.fromJson(dynamic json) {
    _iReferralID = json['iReferralID'];
    _sReferralTitle = json['sReferralTitle'];
    _sReferralName = json['sReferralName'];
    _sReferralFname = json['sReferralFname'];
    _sReferralMname = json['sReferralMname'];
    _sReferralLname = json['sReferralLname'];
    _sReferralEmail = json['sReferralEmail'];
    _sReferralMobile = json['sReferralMobile'];
    _sReferralAddress = json['sReferralAddress'];
    _sReferralDegree = json['sReferralDegree'];
  }
  String? _iReferralID;
  String? _sReferralTitle;
  String? _sReferralName;
  String? _sReferralFname;
  String? _sReferralMname;
  String? _sReferralLname;
  String? _sReferralEmail;
  String? _sReferralMobile;
  String? _sReferralAddress;
  String? _sReferralDegree;
Data copyWith({  String? iReferralID,
  String? sReferralTitle,
  String? sReferralName,
  String? sReferralFname,
  String? sReferralMname,
  String? sReferralLname,
  String? sReferralEmail,
  String? sReferralMobile,
  String? sReferralAddress,
  String? sReferralDegree,
}) => Data(  iReferralID: iReferralID ?? _iReferralID,
  sReferralTitle: sReferralTitle ?? _sReferralTitle,
  sReferralName: sReferralName ?? _sReferralName,
  sReferralFname: sReferralFname ?? _sReferralFname,
  sReferralMname: sReferralMname ?? _sReferralMname,
  sReferralLname: sReferralLname ?? _sReferralLname,
  sReferralEmail: sReferralEmail ?? _sReferralEmail,
  sReferralMobile: sReferralMobile ?? _sReferralMobile,
  sReferralAddress: sReferralAddress ?? _sReferralAddress,
  sReferralDegree: sReferralDegree ?? _sReferralDegree,
);
  String? get iReferralID => _iReferralID;
  String? get sReferralTitle => _sReferralTitle;
  String? get sReferralName => _sReferralName;
  String? get sReferralFname => _sReferralFname;
  String? get sReferralMname => _sReferralMname;
  String? get sReferralLname => _sReferralLname;
  String? get sReferralEmail => _sReferralEmail;
  String? get sReferralMobile => _sReferralMobile;
  String? get sReferralAddress => _sReferralAddress;
  String? get sReferralDegree => _sReferralDegree;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iReferralID'] = _iReferralID;
    map['sReferralTitle'] = _sReferralTitle;
    map['sReferralName'] = _sReferralName;
    map['sReferralFname'] = _sReferralFname;
    map['sReferralMname'] = _sReferralMname;
    map['sReferralLname'] = _sReferralLname;
    map['sReferralEmail'] = _sReferralEmail;
    map['sReferralMobile'] = _sReferralMobile;
    map['sReferralAddress'] = _sReferralAddress;
    map['sReferralDegree'] = _sReferralDegree;
    return map;
  }

}