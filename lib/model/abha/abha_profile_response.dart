/// draw : 1
/// recordsTotal : 22
/// recordsFiltered : 22
/// data : [{"id":"12436354","request_id":"6eb75500-2bcb-4672-ab5a-c8c618b99597","health_id":"shreyas274@abdm","name":"Shreyas Dileep Pathak","counter_no":"1","token_no":"5","request":"{\"requestId\":\"6eb75500-2bcb-4672-ab5a-c8c618b99597\",\"timestamp\":\"2024-11-28T05:26:23.962Z\",\"intent\":{\"type\":\"PROFILE_SHARE\"},\"location\":{\"latitude\":\"18.6326104\",\"longitude\":\"73.7785895\"},\"profile\":{\"hipCode\":\"1\",\"patient\":{\"healthId\":\"shreyas274@abdm\",\"healthIdNumber\":\"91-3285-3172-6276\",\"name\":\"Shreyas Dileep Pathak\",\"gender\":\"M\",\"address\":{\"line\":\"C\\/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik\",\"district\":\"NASHIK\",\"state\":\"MAHARASHTRA\",\"pincode\":null},\"yearOfBirth\":1994,\"monthOfBirth\":4,\"dayOfBirth\":27,\"identifiers\":[{\"type\":\"MOBILE\",\"value\":\"9657461995\"}]}}}","patient":{"healthId":"shreyas274@abdm","healthIdNumber":"91-3285-3172-6276","name":"Shreyas Dileep Pathak","gender":"M","address":{"line":"C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik","district":"NASHIK","state":"MAHARASHTRA","pincode":null},"yearOfBirth":1994,"monthOfBirth":4,"dayOfBirth":27,"identifiers":[{"type":"MOBILE","value":"9657461995"}]},"clinic_id":"1","hfr_id":"IN2710030919","hip_id":"IN2710030919","created_at":"2024-11-28 10:56:24","updated_at":"2024-11-28 10:56:24","patients":[{"id":6480112,"request_id":"4865fed9-fafd-486b-8565-86db5075471f","entity_type":"patient","entity_id":691,"health_id":"shreyas274@abdm","is_primary":0,"status":"linked","linked_on":"2024-11-27 22:00:07","created_at":"2024-11-27T16:30:07.000000Z","updated_at":"2024-11-27T16:30:07.000000Z","deleted_at":null,"hip_id":"IN2710030919","added_by":0,"profile_share_id":null,"access_token":"eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAzMDkxOSIsInN1YiI6InNocmV5YXMyNzRAYWJkbSIsInBhdGllbnRJZCI6InNocmV5YXMyNzRAYWJkbSIsImFiaGFOdW1iZXIiOjkxMzI4NTMxNzI2Mjc2LCJleHAiOjE3NDg0OTMwMDcsImlhdCI6MTczMjcyNTAwNywidHJhbnNhY3Rpb25JZCI6IjlmMjZhZTU1LTI4NmItNDA1Mi04YThjLWYzMWY1MTMzNzdhYSIsImFiaGFBZGRyZXNzIjoic2hyZXlhczI3NEBhYmRtIn0.US6TtA2rmNVOJ8y0uVIv9tmnNdR5aJrHcDVg4FZ4HI7Oaby_0bSQhOb9CaTXs7mTV8vc7LPtLKygzgdPG-m-0srSCDM-fz4BN_SSAZwIMJOBImrTlUJq5RSfJK1nmFviUAZ4G2H7nK5EzmzY48GiPaBaHXiICK-FFZXThZQSe69hhkpNnuGjVODTaBQr1Zj4uPIYdTAhC8EExqIFrWXRs_haCI7a4xuvTDdoltXd_rMgXDBeKFT_czeYyPMQWDYSXz7s4c8Y53iRFRxGXtTfkYYwUPSqqiBj56mAcupRW-dhnGeRhBvIM3wb_wWkH0ntKUYeqI_f6l2uwwNNt1gAdQ","client_id":24}],"iIndex":13,"medixcel_patient":{"iPatientID":691,"sPatientNo":"P10000343","sShortPatientNo":"P10000343","sPatientName":"Shreyas Dileep Pathak","sPatientfName":"Shreyas","sPatientmName":"Dileep","sPatientlName":"Pathak","sAddress":"C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik","sCity":"NASHIK","sState":"MAHARASHTRA","sCountry":"India","iPincode":"","iPhone":"","iMobile":"9657461995","sEmail":"","dDOB":"27-04-1994","iAge":30,"sGender":"Male","sBloodGroup":"","sOfficeAddress":"","sOfficeCity":"","sOfficeState":"","sOfficeCountry":"","iOfficePincode":"0","iOfficePhone":"","iOfficeMobile":"","sOfficeEmail":"","sEmergencyContactName":"","iEmergencyContactNo":"","sEmergencyContactRelation":"","iPrimaryClinicID":"1","sImage":"","iIsVIP":"0","sVIPRemarks":"","iMembershipTypeID":"3","sMembershipType":"Normal","iCorporatePlanID":"0","iCorporateRetailID":"0","iAddedBy":"8","dtAddedOn":"2024-11-27 16:28:27","iIsFrozen":"0","sLastError":null,"iAccessLevelPermission":2,"sPatinetTitle":"Mr","sUID":"","sMedicalCondition":"","sFamilyCode":"","iIsChild":"0","iAgeString":"30 Year(s)","iAgeDays":11285,"iAgeDecimal":30.91780821917808,"sPatientReferenceID":0,"sPatientPrimaryClinicID":"1","sPatientPrimaryClinicName":"Pluscare Diagnostics","sMRN":"","sProfession":"","iProfession":"823","sAgePhase":"","iAutoEmailNotification":0,"sRhesus":"","iIsExternalPatient":null,"sJICPatientNo":"","sLoyaltyCardNo":"","dbDOB":"1994-04-27"},"oSchedule":null,"oAdmission":null},null]

class AbhaProfileResponse {
  AbhaProfileResponse({
      num? draw, 
      num? recordsTotal, 
      num? recordsFiltered, 
      List<AbhaProfileListData>? data,}){
    _draw = draw;
    _recordsTotal = recordsTotal;
    _recordsFiltered = recordsFiltered;
    _data = data;
}

  AbhaProfileResponse.fromJson(dynamic json) {
    _draw = json['draw'];
    _recordsTotal = json['recordsTotal'];
    _recordsFiltered = json['recordsFiltered'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(AbhaProfileListData.fromJson(v));
      });
    }
  }
  num? _draw;
  num? _recordsTotal;
  num? _recordsFiltered;
  List<AbhaProfileListData>? _data;
AbhaProfileResponse copyWith({  num? draw,
  num? recordsTotal,
  num? recordsFiltered,
  List<AbhaProfileListData>? data,
}) => AbhaProfileResponse(  draw: draw ?? _draw,
  recordsTotal: recordsTotal ?? _recordsTotal,
  recordsFiltered: recordsFiltered ?? _recordsFiltered,
  data: data ?? _data,
);
  num? get draw => _draw;
  num? get recordsTotal => _recordsTotal;
  num? get recordsFiltered => _recordsFiltered;
  List<AbhaProfileListData>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['draw'] = _draw;
    map['recordsTotal'] = _recordsTotal;
    map['recordsFiltered'] = _recordsFiltered;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : "12436354"
/// request_id : "6eb75500-2bcb-4672-ab5a-c8c618b99597"
/// health_id : "shreyas274@abdm"
/// name : "Shreyas Dileep Pathak"
/// counter_no : "1"
/// token_no : "5"
/// request : "{\"requestId\":\"6eb75500-2bcb-4672-ab5a-c8c618b99597\",\"timestamp\":\"2024-11-28T05:26:23.962Z\",\"intent\":{\"type\":\"PROFILE_SHARE\"},\"location\":{\"latitude\":\"18.6326104\",\"longitude\":\"73.7785895\"},\"profile\":{\"hipCode\":\"1\",\"patient\":{\"healthId\":\"shreyas274@abdm\",\"healthIdNumber\":\"91-3285-3172-6276\",\"name\":\"Shreyas Dileep Pathak\",\"gender\":\"M\",\"address\":{\"line\":\"C\\/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik\",\"district\":\"NASHIK\",\"state\":\"MAHARASHTRA\",\"pincode\":null},\"yearOfBirth\":1994,\"monthOfBirth\":4,\"dayOfBirth\":27,\"identifiers\":[{\"type\":\"MOBILE\",\"value\":\"9657461995\"}]}}}"
/// patient : {"healthId":"shreyas274@abdm","healthIdNumber":"91-3285-3172-6276","name":"Shreyas Dileep Pathak","gender":"M","address":{"line":"C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik","district":"NASHIK","state":"MAHARASHTRA","pincode":null},"yearOfBirth":1994,"monthOfBirth":4,"dayOfBirth":27,"identifiers":[{"type":"MOBILE","value":"9657461995"}]}
/// clinic_id : "1"
/// hfr_id : "IN2710030919"
/// hip_id : "IN2710030919"
/// created_at : "2024-11-28 10:56:24"
/// updated_at : "2024-11-28 10:56:24"
/// patients : [{"id":6480112,"request_id":"4865fed9-fafd-486b-8565-86db5075471f","entity_type":"patient","entity_id":691,"health_id":"shreyas274@abdm","is_primary":0,"status":"linked","linked_on":"2024-11-27 22:00:07","created_at":"2024-11-27T16:30:07.000000Z","updated_at":"2024-11-27T16:30:07.000000Z","deleted_at":null,"hip_id":"IN2710030919","added_by":0,"profile_share_id":null,"access_token":"eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAzMDkxOSIsInN1YiI6InNocmV5YXMyNzRAYWJkbSIsInBhdGllbnRJZCI6InNocmV5YXMyNzRAYWJkbSIsImFiaGFOdW1iZXIiOjkxMzI4NTMxNzI2Mjc2LCJleHAiOjE3NDg0OTMwMDcsImlhdCI6MTczMjcyNTAwNywidHJhbnNhY3Rpb25JZCI6IjlmMjZhZTU1LTI4NmItNDA1Mi04YThjLWYzMWY1MTMzNzdhYSIsImFiaGFBZGRyZXNzIjoic2hyZXlhczI3NEBhYmRtIn0.US6TtA2rmNVOJ8y0uVIv9tmnNdR5aJrHcDVg4FZ4HI7Oaby_0bSQhOb9CaTXs7mTV8vc7LPtLKygzgdPG-m-0srSCDM-fz4BN_SSAZwIMJOBImrTlUJq5RSfJK1nmFviUAZ4G2H7nK5EzmzY48GiPaBaHXiICK-FFZXThZQSe69hhkpNnuGjVODTaBQr1Zj4uPIYdTAhC8EExqIFrWXRs_haCI7a4xuvTDdoltXd_rMgXDBeKFT_czeYyPMQWDYSXz7s4c8Y53iRFRxGXtTfkYYwUPSqqiBj56mAcupRW-dhnGeRhBvIM3wb_wWkH0ntKUYeqI_f6l2uwwNNt1gAdQ","client_id":24}]
/// iIndex : 13
/// medixcel_patient : {"iPatientID":691,"sPatientNo":"P10000343","sShortPatientNo":"P10000343","sPatientName":"Shreyas Dileep Pathak","sPatientfName":"Shreyas","sPatientmName":"Dileep","sPatientlName":"Pathak","sAddress":"C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik","sCity":"NASHIK","sState":"MAHARASHTRA","sCountry":"India","iPincode":"","iPhone":"","iMobile":"9657461995","sEmail":"","dDOB":"27-04-1994","iAge":30,"sGender":"Male","sBloodGroup":"","sOfficeAddress":"","sOfficeCity":"","sOfficeState":"","sOfficeCountry":"","iOfficePincode":"0","iOfficePhone":"","iOfficeMobile":"","sOfficeEmail":"","sEmergencyContactName":"","iEmergencyContactNo":"","sEmergencyContactRelation":"","iPrimaryClinicID":"1","sImage":"","iIsVIP":"0","sVIPRemarks":"","iMembershipTypeID":"3","sMembershipType":"Normal","iCorporatePlanID":"0","iCorporateRetailID":"0","iAddedBy":"8","dtAddedOn":"2024-11-27 16:28:27","iIsFrozen":"0","sLastError":null,"iAccessLevelPermission":2,"sPatinetTitle":"Mr","sUID":"","sMedicalCondition":"","sFamilyCode":"","iIsChild":"0","iAgeString":"30 Year(s)","iAgeDays":11285,"iAgeDecimal":30.91780821917808,"sPatientReferenceID":0,"sPatientPrimaryClinicID":"1","sPatientPrimaryClinicName":"Pluscare Diagnostics","sMRN":"","sProfession":"","iProfession":"823","sAgePhase":"","iAutoEmailNotification":0,"sRhesus":"","iIsExternalPatient":null,"sJICPatientNo":"","sLoyaltyCardNo":"","dbDOB":"1994-04-27"}
/// oSchedule : null
/// oAdmission : null

class AbhaProfileListData {
  AbhaProfileListData({
      String? id, 
      String? requestId, 
      String? healthId, 
      String? name, 
      String? counterNo, 
      String? tokenNo, 
      String? request, 
      Patient? patient, 
      String? clinicId, 
      String? hfrId, 
      String? hipId, 
      String? createdAt, 
      String? updatedAt, 
      List<Patients>? patients, 
      num? iIndex, 
      MedixcelPatient? medixcelPatient, 
      dynamic oSchedule, 
      dynamic oAdmission,}){
    _id = id;
    _requestId = requestId;
    _healthId = healthId;
    _name = name;
    _counterNo = counterNo;
    _tokenNo = tokenNo;
    _request = request;
    _patient = patient;
    _clinicId = clinicId;
    _hfrId = hfrId;
    _hipId = hipId;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _patients = patients;
    _iIndex = iIndex;
    _medixcelPatient = medixcelPatient;
    _oSchedule = oSchedule;
    _oAdmission = oAdmission;
}

  AbhaProfileListData.fromJson(dynamic json) {
    _id = json['id'];
    _requestId = json['request_id'];
    _healthId = json['health_id'];
    _name = json['name'];
    _counterNo = json['counter_no'];
    _tokenNo = json['token_no'];
    _request = json['request'];
    _patient = json['patient'] != null ? Patient.fromJson(json['patient']) : null;
    _clinicId = json['clinic_id'];
    _hfrId = json['hfr_id'];
    _hipId = json['hip_id'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    if (json['patients'] != null) {
      _patients = [];
      json['patients'].forEach((v) {
        _patients?.add(Patients.fromJson(v));
      });
    }
    _iIndex = json['iIndex'];
    _medixcelPatient = json['medixcel_patient'] != null ? MedixcelPatient.fromJson(json['medixcel_patient']) : null;
    _oSchedule = json['oSchedule'];
    _oAdmission = json['oAdmission'];
  }
  String? _id;
  String? _requestId;
  String? _healthId;
  String? _name;
  String? _counterNo;
  String? _tokenNo;
  String? _request;
  Patient? _patient;
  String? _clinicId;
  String? _hfrId;
  String? _hipId;
  String? _createdAt;
  String? _updatedAt;
  List<Patients>? _patients;
  num? _iIndex;
  MedixcelPatient? _medixcelPatient;
  dynamic _oSchedule;
  dynamic _oAdmission;
  AbhaProfileListData copyWith({  String? id,
  String? requestId,
  String? healthId,
  String? name,
  String? counterNo,
  String? tokenNo,
  String? request,
  Patient? patient,
  String? clinicId,
  String? hfrId,
  String? hipId,
  String? createdAt,
  String? updatedAt,
  List<Patients>? patients,
  num? iIndex,
  MedixcelPatient? medixcelPatient,
  dynamic oSchedule,
  dynamic oAdmission,
}) => AbhaProfileListData(  id: id ?? _id,
  requestId: requestId ?? _requestId,
  healthId: healthId ?? _healthId,
  name: name ?? _name,
  counterNo: counterNo ?? _counterNo,
  tokenNo: tokenNo ?? _tokenNo,
  request: request ?? _request,
  patient: patient ?? _patient,
  clinicId: clinicId ?? _clinicId,
  hfrId: hfrId ?? _hfrId,
  hipId: hipId ?? _hipId,
  createdAt: createdAt ?? _createdAt,
  updatedAt: updatedAt ?? _updatedAt,
  patients: patients ?? _patients,
  iIndex: iIndex ?? _iIndex,
  medixcelPatient: medixcelPatient ?? _medixcelPatient,
  oSchedule: oSchedule ?? _oSchedule,
  oAdmission: oAdmission ?? _oAdmission,
);
  String? get id => _id;
  String? get requestId => _requestId;
  String? get healthId => _healthId;
  String? get name => _name;
  String? get counterNo => _counterNo;
  String? get tokenNo => _tokenNo;
  String? get request => _request;
  Patient? get patient => _patient;
  String? get clinicId => _clinicId;
  String? get hfrId => _hfrId;
  String? get hipId => _hipId;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  List<Patients>? get patients => _patients;
  num? get iIndex => _iIndex;
  MedixcelPatient? get medixcelPatient => _medixcelPatient;
  dynamic get oSchedule => _oSchedule;
  dynamic get oAdmission => _oAdmission;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['request_id'] = _requestId;
    map['health_id'] = _healthId;
    map['name'] = _name;
    map['counter_no'] = _counterNo;
    map['token_no'] = _tokenNo;
    map['request'] = _request;
    if (_patient != null) {
      map['patient'] = _patient?.toJson();
    }
    map['clinic_id'] = _clinicId;
    map['hfr_id'] = _hfrId;
    map['hip_id'] = _hipId;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    if (_patients != null) {
      map['patients'] = _patients?.map((v) => v.toJson()).toList();
    }
    map['iIndex'] = _iIndex;
    if (_medixcelPatient != null) {
      map['medixcel_patient'] = _medixcelPatient?.toJson();
    }
    map['oSchedule'] = _oSchedule;
    map['oAdmission'] = _oAdmission;
    return map;
  }

}

/// iPatientID : 691
/// sPatientNo : "P10000343"
/// sShortPatientNo : "P10000343"
/// sPatientName : "Shreyas Dileep Pathak"
/// sPatientfName : "Shreyas"
/// sPatientmName : "Dileep"
/// sPatientlName : "Pathak"
/// sAddress : "C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik"
/// sCity : "NASHIK"
/// sState : "MAHARASHTRA"
/// sCountry : "India"
/// iPincode : ""
/// iPhone : ""
/// iMobile : "9657461995"
/// sEmail : ""
/// dDOB : "27-04-1994"
/// iAge : 30
/// sGender : "Male"
/// sBloodGroup : ""
/// sOfficeAddress : ""
/// sOfficeCity : ""
/// sOfficeState : ""
/// sOfficeCountry : ""
/// iOfficePincode : "0"
/// iOfficePhone : ""
/// iOfficeMobile : ""
/// sOfficeEmail : ""
/// sEmergencyContactName : ""
/// iEmergencyContactNo : ""
/// sEmergencyContactRelation : ""
/// iPrimaryClinicID : "1"
/// sImage : ""
/// iIsVIP : "0"
/// sVIPRemarks : ""
/// iMembershipTypeID : "3"
/// sMembershipType : "Normal"
/// iCorporatePlanID : "0"
/// iCorporateRetailID : "0"
/// iAddedBy : "8"
/// dtAddedOn : "2024-11-27 16:28:27"
/// iIsFrozen : "0"
/// sLastError : null
/// iAccessLevelPermission : 2
/// sPatinetTitle : "Mr"
/// sUID : ""
/// sMedicalCondition : ""
/// sFamilyCode : ""
/// iIsChild : "0"
/// iAgeString : "30 Year(s)"
/// iAgeDays : 11285
/// iAgeDecimal : 30.91780821917808
/// sPatientReferenceID : 0
/// sPatientPrimaryClinicID : "1"
/// sPatientPrimaryClinicName : "Pluscare Diagnostics"
/// sMRN : ""
/// sProfession : ""
/// iProfession : "823"
/// sAgePhase : ""
/// iAutoEmailNotification : 0
/// sRhesus : ""
/// iIsExternalPatient : null
/// sJICPatientNo : ""
/// sLoyaltyCardNo : ""
/// dbDOB : "1994-04-27"

class MedixcelPatient {
  MedixcelPatient({
      num? iPatientID, 
      String? sPatientNo, 
      String? sShortPatientNo, 
      String? sPatientName, 
      String? sPatientfName, 
      String? sPatientmName, 
      String? sPatientlName, 
      String? sAddress, 
      String? sCity, 
      String? sState, 
      String? sCountry, 
      String? iPincode, 
      String? iPhone, 
      String? iMobile, 
      String? sEmail, 
      String? dDOB,
    String? iAge,
      String? sGender, 
      String? sBloodGroup, 
      String? sOfficeAddress, 
      String? sOfficeCity, 
      String? sOfficeState, 
      String? sOfficeCountry, 
      String? iOfficePincode, 
      String? iOfficePhone, 
      String? iOfficeMobile, 
      String? sOfficeEmail, 
      String? sEmergencyContactName, 
      String? iEmergencyContactNo, 
      String? sEmergencyContactRelation, 
      String? iPrimaryClinicID, 
      String? sImage, 
      String? iIsVIP, 
      String? sVIPRemarks, 
      String? iMembershipTypeID, 
      String? sMembershipType, 
      String? iCorporatePlanID, 
      String? iCorporateRetailID, 
      String? iAddedBy, 
      String? dtAddedOn, 
      String? iIsFrozen, 
      dynamic sLastError, 
      num? iAccessLevelPermission, 
      String? sPatinetTitle, 
      String? sUID, 
      String? sMedicalCondition, 
      String? sFamilyCode, 
      String? iIsChild, 
      String? iAgeString, 
      num? iAgeDays, 
      num? iAgeDecimal, 
      num? sPatientReferenceID, 
      String? sPatientPrimaryClinicID, 
      String? sPatientPrimaryClinicName, 
      String? sMRN, 
      String? sProfession, 
      String? iProfession, 
      String? sAgePhase, 
      num? iAutoEmailNotification, 
      String? sRhesus, 
      dynamic iIsExternalPatient, 
      String? sJICPatientNo, 
      String? sLoyaltyCardNo, 
      String? dbDOB,}){
    _iPatientID = iPatientID;
    _sPatientNo = sPatientNo;
    _sShortPatientNo = sShortPatientNo;
    _sPatientName = sPatientName;
    _sPatientfName = sPatientfName;
    _sPatientmName = sPatientmName;
    _sPatientlName = sPatientlName;
    _sAddress = sAddress;
    _sCity = sCity;
    _sState = sState;
    _sCountry = sCountry;
    _iPincode = iPincode;
    _iPhone = iPhone;
    _iMobile = iMobile;
    _sEmail = sEmail;
    _dDOB = dDOB;
    _iAge = iAge;
    _sGender = sGender;
    _sBloodGroup = sBloodGroup;
    _sOfficeAddress = sOfficeAddress;
    _sOfficeCity = sOfficeCity;
    _sOfficeState = sOfficeState;
    _sOfficeCountry = sOfficeCountry;
    _iOfficePincode = iOfficePincode;
    _iOfficePhone = iOfficePhone;
    _iOfficeMobile = iOfficeMobile;
    _sOfficeEmail = sOfficeEmail;
    _sEmergencyContactName = sEmergencyContactName;
    _iEmergencyContactNo = iEmergencyContactNo;
    _sEmergencyContactRelation = sEmergencyContactRelation;
    _iPrimaryClinicID = iPrimaryClinicID;
    _sImage = sImage;
    _iIsVIP = iIsVIP;
    _sVIPRemarks = sVIPRemarks;
    _iMembershipTypeID = iMembershipTypeID;
    _sMembershipType = sMembershipType;
    _iCorporatePlanID = iCorporatePlanID;
    _iCorporateRetailID = iCorporateRetailID;
    _iAddedBy = iAddedBy;
    _dtAddedOn = dtAddedOn;
    _iIsFrozen = iIsFrozen;
    _sLastError = sLastError;
    _iAccessLevelPermission = iAccessLevelPermission;
    _sPatinetTitle = sPatinetTitle;
    _sUID = sUID;
    _sMedicalCondition = sMedicalCondition;
    _sFamilyCode = sFamilyCode;
    _iIsChild = iIsChild;
    _iAgeString = iAgeString;
    _iAgeDays = iAgeDays;
    _iAgeDecimal = iAgeDecimal;
    _sPatientReferenceID = sPatientReferenceID;
    _sPatientPrimaryClinicID = sPatientPrimaryClinicID;
    _sPatientPrimaryClinicName = sPatientPrimaryClinicName;
    _sMRN = sMRN;
    _sProfession = sProfession;
    _iProfession = iProfession;
    _sAgePhase = sAgePhase;
    _iAutoEmailNotification = iAutoEmailNotification;
    _sRhesus = sRhesus;
    _iIsExternalPatient = iIsExternalPatient;
    _sJICPatientNo = sJICPatientNo;
    _sLoyaltyCardNo = sLoyaltyCardNo;
    _dbDOB = dbDOB;
}

  MedixcelPatient.fromJson(dynamic json) {
    _iPatientID = json['iPatientID'];
    _sPatientNo = json['sPatientNo'];
    _sShortPatientNo = json['sShortPatientNo'];
    _sPatientName = json['sPatientName'];
    _sPatientfName = json['sPatientfName'];
    _sPatientmName = json['sPatientmName'];
    _sPatientlName = json['sPatientlName'];
    _sAddress = json['sAddress'];
    _sCity = json['sCity'];
    _sState = json['sState'];
    _sCountry = json['sCountry'];
    _iPincode = json['iPincode'];
    _iPhone = json['iPhone'];
    _iMobile = json['iMobile'];
    _sEmail = json['sEmail'];
    _dDOB = json['dDOB'];
    //_iAge = json['iAge'];
    _sGender = json['sGender'];
    _sBloodGroup = json['sBloodGroup'];
    _sOfficeAddress = json['sOfficeAddress'];
    _sOfficeCity = json['sOfficeCity'];
    _sOfficeState = json['sOfficeState'];
    _sOfficeCountry = json['sOfficeCountry'];
    _iOfficePincode = json['iOfficePincode'];
    _iOfficePhone = json['iOfficePhone'];
    _iOfficeMobile = json['iOfficeMobile'];
    _sOfficeEmail = json['sOfficeEmail'];
    _sEmergencyContactName = json['sEmergencyContactName'];
    _iEmergencyContactNo = json['iEmergencyContactNo'];
    _sEmergencyContactRelation = json['sEmergencyContactRelation'];
    _iPrimaryClinicID = json['iPrimaryClinicID'];
    _sImage = json['sImage'];
    _iIsVIP = json['iIsVIP'];
    _sVIPRemarks = json['sVIPRemarks'];
    _iMembershipTypeID = json['iMembershipTypeID'];
    _sMembershipType = json['sMembershipType'];
    _iCorporatePlanID = json['iCorporatePlanID'];
    _iCorporateRetailID = json['iCorporateRetailID'];
    _iAddedBy = json['iAddedBy'];
    _dtAddedOn = json['dtAddedOn'];
    _iIsFrozen = json['iIsFrozen'];
    _sLastError = json['sLastError'];
    _iAccessLevelPermission = json['iAccessLevelPermission'];
    _sPatinetTitle = json['sPatinetTitle'];
    _sUID = json['sUID'];
    _sMedicalCondition = json['sMedicalCondition'];
    _sFamilyCode = json['sFamilyCode'];
    _iIsChild = json['iIsChild'];
    _iAgeString = json['iAgeString'];
    _iAgeDays = json['iAgeDays'];
    _iAgeDecimal = json['iAgeDecimal'];
    _sPatientReferenceID = json['sPatientReferenceID'];
    _sPatientPrimaryClinicID = json['sPatientPrimaryClinicID'];
    _sPatientPrimaryClinicName = json['sPatientPrimaryClinicName'];
    _sMRN = json['sMRN'];
    _sProfession = json['sProfession'];
    _iProfession = json['iProfession'];
    _sAgePhase = json['sAgePhase'];
    _iAutoEmailNotification = json['iAutoEmailNotification'];
    _sRhesus = json['sRhesus'];
    _iIsExternalPatient = json['iIsExternalPatient'];
    _sJICPatientNo = json['sJICPatientNo'];
    _sLoyaltyCardNo = json['sLoyaltyCardNo'];
    _dbDOB = json['dbDOB'];
  }
  num? _iPatientID;
  String? _sPatientNo;
  String? _sShortPatientNo;
  String? _sPatientName;
  String? _sPatientfName;
  String? _sPatientmName;
  String? _sPatientlName;
  String? _sAddress;
  String? _sCity;
  String? _sState;
  String? _sCountry;
  String? _iPincode;
  String? _iPhone;
  String? _iMobile;
  String? _sEmail;
  String? _dDOB;
  String? _iAge;
  String? _sGender;
  String? _sBloodGroup;
  String? _sOfficeAddress;
  String? _sOfficeCity;
  String? _sOfficeState;
  String? _sOfficeCountry;
  String? _iOfficePincode;
  String? _iOfficePhone;
  String? _iOfficeMobile;
  String? _sOfficeEmail;
  String? _sEmergencyContactName;
  String? _iEmergencyContactNo;
  String? _sEmergencyContactRelation;
  String? _iPrimaryClinicID;
  String? _sImage;
  String? _iIsVIP;
  String? _sVIPRemarks;
  String? _iMembershipTypeID;
  String? _sMembershipType;
  String? _iCorporatePlanID;
  String? _iCorporateRetailID;
  String? _iAddedBy;
  String? _dtAddedOn;
  String? _iIsFrozen;
  dynamic _sLastError;
  num? _iAccessLevelPermission;
  String? _sPatinetTitle;
  String? _sUID;
  String? _sMedicalCondition;
  String? _sFamilyCode;
  String? _iIsChild;
  String? _iAgeString;
  num? _iAgeDays;
  num? _iAgeDecimal;
  num? _sPatientReferenceID;
  String? _sPatientPrimaryClinicID;
  String? _sPatientPrimaryClinicName;
  String? _sMRN;
  String? _sProfession;
  String? _iProfession;
  String? _sAgePhase;
  num? _iAutoEmailNotification;
  String? _sRhesus;
  dynamic _iIsExternalPatient;
  String? _sJICPatientNo;
  String? _sLoyaltyCardNo;
  String? _dbDOB;
MedixcelPatient copyWith({  num? iPatientID,
  String? sPatientNo,
  String? sShortPatientNo,
  String? sPatientName,
  String? sPatientfName,
  String? sPatientmName,
  String? sPatientlName,
  String? sAddress,
  String? sCity,
  String? sState,
  String? sCountry,
  String? iPincode,
  String? iPhone,
  String? iMobile,
  String? sEmail,
  String? dDOB,
  String? iAge,
  String? sGender,
  String? sBloodGroup,
  String? sOfficeAddress,
  String? sOfficeCity,
  String? sOfficeState,
  String? sOfficeCountry,
  String? iOfficePincode,
  String? iOfficePhone,
  String? iOfficeMobile,
  String? sOfficeEmail,
  String? sEmergencyContactName,
  String? iEmergencyContactNo,
  String? sEmergencyContactRelation,
  String? iPrimaryClinicID,
  String? sImage,
  String? iIsVIP,
  String? sVIPRemarks,
  String? iMembershipTypeID,
  String? sMembershipType,
  String? iCorporatePlanID,
  String? iCorporateRetailID,
  String? iAddedBy,
  String? dtAddedOn,
  String? iIsFrozen,
  dynamic sLastError,
  num? iAccessLevelPermission,
  String? sPatinetTitle,
  String? sUID,
  String? sMedicalCondition,
  String? sFamilyCode,
  String? iIsChild,
  String? iAgeString,
  num? iAgeDays,
  num? iAgeDecimal,
  num? sPatientReferenceID,
  String? sPatientPrimaryClinicID,
  String? sPatientPrimaryClinicName,
  String? sMRN,
  String? sProfession,
  String? iProfession,
  String? sAgePhase,
  num? iAutoEmailNotification,
  String? sRhesus,
  dynamic iIsExternalPatient,
  String? sJICPatientNo,
  String? sLoyaltyCardNo,
  String? dbDOB,
}) => MedixcelPatient(  iPatientID: iPatientID ?? _iPatientID,
  sPatientNo: sPatientNo ?? _sPatientNo,
  sShortPatientNo: sShortPatientNo ?? _sShortPatientNo,
  sPatientName: sPatientName ?? _sPatientName,
  sPatientfName: sPatientfName ?? _sPatientfName,
  sPatientmName: sPatientmName ?? _sPatientmName,
  sPatientlName: sPatientlName ?? _sPatientlName,
  sAddress: sAddress ?? _sAddress,
  sCity: sCity ?? _sCity,
  sState: sState ?? _sState,
  sCountry: sCountry ?? _sCountry,
  iPincode: iPincode ?? _iPincode,
  iPhone: iPhone ?? _iPhone,
  iMobile: iMobile ?? _iMobile,
  sEmail: sEmail ?? _sEmail,
  dDOB: dDOB ?? _dDOB,
  iAge: iAge ?? _iAge,
  sGender: sGender ?? _sGender,
  sBloodGroup: sBloodGroup ?? _sBloodGroup,
  sOfficeAddress: sOfficeAddress ?? _sOfficeAddress,
  sOfficeCity: sOfficeCity ?? _sOfficeCity,
  sOfficeState: sOfficeState ?? _sOfficeState,
  sOfficeCountry: sOfficeCountry ?? _sOfficeCountry,
  iOfficePincode: iOfficePincode ?? _iOfficePincode,
  iOfficePhone: iOfficePhone ?? _iOfficePhone,
  iOfficeMobile: iOfficeMobile ?? _iOfficeMobile,
  sOfficeEmail: sOfficeEmail ?? _sOfficeEmail,
  sEmergencyContactName: sEmergencyContactName ?? _sEmergencyContactName,
  iEmergencyContactNo: iEmergencyContactNo ?? _iEmergencyContactNo,
  sEmergencyContactRelation: sEmergencyContactRelation ?? _sEmergencyContactRelation,
  iPrimaryClinicID: iPrimaryClinicID ?? _iPrimaryClinicID,
  sImage: sImage ?? _sImage,
  iIsVIP: iIsVIP ?? _iIsVIP,
  sVIPRemarks: sVIPRemarks ?? _sVIPRemarks,
  iMembershipTypeID: iMembershipTypeID ?? _iMembershipTypeID,
  sMembershipType: sMembershipType ?? _sMembershipType,
  iCorporatePlanID: iCorporatePlanID ?? _iCorporatePlanID,
  iCorporateRetailID: iCorporateRetailID ?? _iCorporateRetailID,
  iAddedBy: iAddedBy ?? _iAddedBy,
  dtAddedOn: dtAddedOn ?? _dtAddedOn,
  iIsFrozen: iIsFrozen ?? _iIsFrozen,
  sLastError: sLastError ?? _sLastError,
  iAccessLevelPermission: iAccessLevelPermission ?? _iAccessLevelPermission,
  sPatinetTitle: sPatinetTitle ?? _sPatinetTitle,
  sUID: sUID ?? _sUID,
  sMedicalCondition: sMedicalCondition ?? _sMedicalCondition,
  sFamilyCode: sFamilyCode ?? _sFamilyCode,
  iIsChild: iIsChild ?? _iIsChild,
  iAgeString: iAgeString ?? _iAgeString,
  iAgeDays: iAgeDays ?? _iAgeDays,
  iAgeDecimal: iAgeDecimal ?? _iAgeDecimal,
  sPatientReferenceID: sPatientReferenceID ?? _sPatientReferenceID,
  sPatientPrimaryClinicID: sPatientPrimaryClinicID ?? _sPatientPrimaryClinicID,
  sPatientPrimaryClinicName: sPatientPrimaryClinicName ?? _sPatientPrimaryClinicName,
  sMRN: sMRN ?? _sMRN,
  sProfession: sProfession ?? _sProfession,
  iProfession: iProfession ?? _iProfession,
  sAgePhase: sAgePhase ?? _sAgePhase,
  iAutoEmailNotification: iAutoEmailNotification ?? _iAutoEmailNotification,
  sRhesus: sRhesus ?? _sRhesus,
  iIsExternalPatient: iIsExternalPatient ?? _iIsExternalPatient,
  sJICPatientNo: sJICPatientNo ?? _sJICPatientNo,
  sLoyaltyCardNo: sLoyaltyCardNo ?? _sLoyaltyCardNo,
  dbDOB: dbDOB ?? _dbDOB,
);
  num? get iPatientID => _iPatientID;
  String? get sPatientNo => _sPatientNo;
  String? get sShortPatientNo => _sShortPatientNo;
  String? get sPatientName => _sPatientName;
  String? get sPatientfName => _sPatientfName;
  String? get sPatientmName => _sPatientmName;
  String? get sPatientlName => _sPatientlName;
  String? get sAddress => _sAddress;
  String? get sCity => _sCity;
  String? get sState => _sState;
  String? get sCountry => _sCountry;
  String? get iPincode => _iPincode;
  String? get iPhone => _iPhone;
  String? get iMobile => _iMobile;
  String? get sEmail => _sEmail;
  String? get dDOB => _dDOB;
  String? get iAge => _iAge;
  String? get sGender => _sGender;
  String? get sBloodGroup => _sBloodGroup;
  String? get sOfficeAddress => _sOfficeAddress;
  String? get sOfficeCity => _sOfficeCity;
  String? get sOfficeState => _sOfficeState;
  String? get sOfficeCountry => _sOfficeCountry;
  String? get iOfficePincode => _iOfficePincode;
  String? get iOfficePhone => _iOfficePhone;
  String? get iOfficeMobile => _iOfficeMobile;
  String? get sOfficeEmail => _sOfficeEmail;
  String? get sEmergencyContactName => _sEmergencyContactName;
  String? get iEmergencyContactNo => _iEmergencyContactNo;
  String? get sEmergencyContactRelation => _sEmergencyContactRelation;
  String? get iPrimaryClinicID => _iPrimaryClinicID;
  String? get sImage => _sImage;
  String? get iIsVIP => _iIsVIP;
  String? get sVIPRemarks => _sVIPRemarks;
  String? get iMembershipTypeID => _iMembershipTypeID;
  String? get sMembershipType => _sMembershipType;
  String? get iCorporatePlanID => _iCorporatePlanID;
  String? get iCorporateRetailID => _iCorporateRetailID;
  String? get iAddedBy => _iAddedBy;
  String? get dtAddedOn => _dtAddedOn;
  String? get iIsFrozen => _iIsFrozen;
  dynamic get sLastError => _sLastError;
  num? get iAccessLevelPermission => _iAccessLevelPermission;
  String? get sPatinetTitle => _sPatinetTitle;
  String? get sUID => _sUID;
  String? get sMedicalCondition => _sMedicalCondition;
  String? get sFamilyCode => _sFamilyCode;
  String? get iIsChild => _iIsChild;
  String? get iAgeString => _iAgeString;
  num? get iAgeDays => _iAgeDays;
  num? get iAgeDecimal => _iAgeDecimal;
  num? get sPatientReferenceID => _sPatientReferenceID;
  String? get sPatientPrimaryClinicID => _sPatientPrimaryClinicID;
  String? get sPatientPrimaryClinicName => _sPatientPrimaryClinicName;
  String? get sMRN => _sMRN;
  String? get sProfession => _sProfession;
  String? get iProfession => _iProfession;
  String? get sAgePhase => _sAgePhase;
  num? get iAutoEmailNotification => _iAutoEmailNotification;
  String? get sRhesus => _sRhesus;
  dynamic get iIsExternalPatient => _iIsExternalPatient;
  String? get sJICPatientNo => _sJICPatientNo;
  String? get sLoyaltyCardNo => _sLoyaltyCardNo;
  String? get dbDOB => _dbDOB;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['iPatientID'] = _iPatientID;
    map['sPatientNo'] = _sPatientNo;
    map['sShortPatientNo'] = _sShortPatientNo;
    map['sPatientName'] = _sPatientName;
    map['sPatientfName'] = _sPatientfName;
    map['sPatientmName'] = _sPatientmName;
    map['sPatientlName'] = _sPatientlName;
    map['sAddress'] = _sAddress;
    map['sCity'] = _sCity;
    map['sState'] = _sState;
    map['sCountry'] = _sCountry;
    map['iPincode'] = _iPincode;
    map['iPhone'] = _iPhone;
    map['iMobile'] = _iMobile;
    map['sEmail'] = _sEmail;
    map['dDOB'] = _dDOB;
    map['iAge'] = _iAge;
    map['sGender'] = _sGender;
    map['sBloodGroup'] = _sBloodGroup;
    map['sOfficeAddress'] = _sOfficeAddress;
    map['sOfficeCity'] = _sOfficeCity;
    map['sOfficeState'] = _sOfficeState;
    map['sOfficeCountry'] = _sOfficeCountry;
    map['iOfficePincode'] = _iOfficePincode;
    map['iOfficePhone'] = _iOfficePhone;
    map['iOfficeMobile'] = _iOfficeMobile;
    map['sOfficeEmail'] = _sOfficeEmail;
    map['sEmergencyContactName'] = _sEmergencyContactName;
    map['iEmergencyContactNo'] = _iEmergencyContactNo;
    map['sEmergencyContactRelation'] = _sEmergencyContactRelation;
    map['iPrimaryClinicID'] = _iPrimaryClinicID;
    map['sImage'] = _sImage;
    map['iIsVIP'] = _iIsVIP;
    map['sVIPRemarks'] = _sVIPRemarks;
    map['iMembershipTypeID'] = _iMembershipTypeID;
    map['sMembershipType'] = _sMembershipType;
    map['iCorporatePlanID'] = _iCorporatePlanID;
    map['iCorporateRetailID'] = _iCorporateRetailID;
    map['iAddedBy'] = _iAddedBy;
    map['dtAddedOn'] = _dtAddedOn;
    map['iIsFrozen'] = _iIsFrozen;
    map['sLastError'] = _sLastError;
    map['iAccessLevelPermission'] = _iAccessLevelPermission;
    map['sPatinetTitle'] = _sPatinetTitle;
    map['sUID'] = _sUID;
    map['sMedicalCondition'] = _sMedicalCondition;
    map['sFamilyCode'] = _sFamilyCode;
    map['iIsChild'] = _iIsChild;
    map['iAgeString'] = _iAgeString;
    map['iAgeDays'] = _iAgeDays;
    map['iAgeDecimal'] = _iAgeDecimal;
    map['sPatientReferenceID'] = _sPatientReferenceID;
    map['sPatientPrimaryClinicID'] = _sPatientPrimaryClinicID;
    map['sPatientPrimaryClinicName'] = _sPatientPrimaryClinicName;
    map['sMRN'] = _sMRN;
    map['sProfession'] = _sProfession;
    map['iProfession'] = _iProfession;
    map['sAgePhase'] = _sAgePhase;
    map['iAutoEmailNotification'] = _iAutoEmailNotification;
    map['sRhesus'] = _sRhesus;
    map['iIsExternalPatient'] = _iIsExternalPatient;
    map['sJICPatientNo'] = _sJICPatientNo;
    map['sLoyaltyCardNo'] = _sLoyaltyCardNo;
    map['dbDOB'] = _dbDOB;
    return map;
  }

}

/// id : 6480112
/// request_id : "4865fed9-fafd-486b-8565-86db5075471f"
/// entity_type : "patient"
/// entity_id : 691
/// health_id : "shreyas274@abdm"
/// is_primary : 0
/// status : "linked"
/// linked_on : "2024-11-27 22:00:07"
/// created_at : "2024-11-27T16:30:07.000000Z"
/// updated_at : "2024-11-27T16:30:07.000000Z"
/// deleted_at : null
/// hip_id : "IN2710030919"
/// added_by : 0
/// profile_share_id : null
/// access_token : "eyJhbGciOiJSUzUxMiJ9.eyJoaXBJZCI6IklOMjcxMDAzMDkxOSIsInN1YiI6InNocmV5YXMyNzRAYWJkbSIsInBhdGllbnRJZCI6InNocmV5YXMyNzRAYWJkbSIsImFiaGFOdW1iZXIiOjkxMzI4NTMxNzI2Mjc2LCJleHAiOjE3NDg0OTMwMDcsImlhdCI6MTczMjcyNTAwNywidHJhbnNhY3Rpb25JZCI6IjlmMjZhZTU1LTI4NmItNDA1Mi04YThjLWYzMWY1MTMzNzdhYSIsImFiaGFBZGRyZXNzIjoic2hyZXlhczI3NEBhYmRtIn0.US6TtA2rmNVOJ8y0uVIv9tmnNdR5aJrHcDVg4FZ4HI7Oaby_0bSQhOb9CaTXs7mTV8vc7LPtLKygzgdPG-m-0srSCDM-fz4BN_SSAZwIMJOBImrTlUJq5RSfJK1nmFviUAZ4G2H7nK5EzmzY48GiPaBaHXiICK-FFZXThZQSe69hhkpNnuGjVODTaBQr1Zj4uPIYdTAhC8EExqIFrWXRs_haCI7a4xuvTDdoltXd_rMgXDBeKFT_czeYyPMQWDYSXz7s4c8Y53iRFRxGXtTfkYYwUPSqqiBj56mAcupRW-dhnGeRhBvIM3wb_wWkH0ntKUYeqI_f6l2uwwNNt1gAdQ"
/// client_id : 24

class Patients {
  Patients({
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

  Patients.fromJson(dynamic json) {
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
Patients copyWith({  num? id,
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
}) => Patients(  id: id ?? _id,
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

/// healthId : "shreyas274@abdm"
/// healthIdNumber : "91-3285-3172-6276"
/// name : "Shreyas Dileep Pathak"
/// gender : "M"
/// address : {"line":"C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik","district":"NASHIK","state":"MAHARASHTRA","pincode":null}
/// yearOfBirth : 1994
/// monthOfBirth : 4
/// dayOfBirth : 27
/// identifiers : [{"type":"MOBILE","value":"9657461995"}]

class Patient {
  Patient({
      String? healthId, 
      String? healthIdNumber, 
      String? name, 
      String? gender, 
      Address? address,
      int? yearOfBirth,
      int? monthOfBirth,
      int? dayOfBirth,
      List<Identifiers>? identifiers,}){
    _healthId = healthId;
    _healthIdNumber = healthIdNumber;
    _name = name;
    _gender = gender;
    _address = address;
    _yearOfBirth = yearOfBirth;
    _monthOfBirth = monthOfBirth;
    _dayOfBirth = dayOfBirth;
    _identifiers = identifiers;
}

  Patient.fromJson(dynamic json) {
    _healthId = json['healthId'];
    _healthIdNumber = json['healthIdNumber'];
    _name = json['name'];
    _gender = json['gender'];
    _address = json['address'] != null ? Address.fromJson(json['address']) : null;
    _yearOfBirth = json['yearOfBirth'];
    _monthOfBirth = json['monthOfBirth'];
    _dayOfBirth = json['dayOfBirth'];
    if (json['identifiers'] != null) {
      _identifiers = [];
      json['identifiers'].forEach((v) {
        _identifiers?.add(Identifiers.fromJson(v));
      });
    }
  }
  String? _healthId;
  String? _healthIdNumber;
  String? _name;
  String? _gender;
  Address? _address;
  int? _yearOfBirth;
  int? _monthOfBirth;
  int? _dayOfBirth;
  List<Identifiers>? _identifiers;
Patient copyWith({  String? healthId,
  String? healthIdNumber,
  String? name,
  String? gender,
  Address? address,
  int? yearOfBirth,
  int? monthOfBirth,
  int? dayOfBirth,
  List<Identifiers>? identifiers,
}) => Patient(  healthId: healthId ?? _healthId,
  healthIdNumber: healthIdNumber ?? _healthIdNumber,
  name: name ?? _name,
  gender: gender ?? _gender,
  address: address ?? _address,
  yearOfBirth: yearOfBirth ?? _yearOfBirth,
  monthOfBirth: monthOfBirth ?? _monthOfBirth,
  dayOfBirth: dayOfBirth ?? _dayOfBirth,
  identifiers: identifiers ?? _identifiers,
);
  String? get healthId => _healthId;
  String? get healthIdNumber => _healthIdNumber;
  String? get name => _name;
  String? get gender => _gender;
  Address? get address => _address;
  int? get yearOfBirth => _yearOfBirth;
  int? get monthOfBirth => _monthOfBirth;
  int? get dayOfBirth => _dayOfBirth;
  List<Identifiers>? get identifiers => _identifiers;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['healthId'] = _healthId;
    map['healthIdNumber'] = _healthIdNumber;
    map['name'] = _name;
    map['gender'] = _gender;
    if (_address != null) {
      map['address'] = _address?.toJson();
    }
    map['yearOfBirth'] = _yearOfBirth;
    map['monthOfBirth'] = _monthOfBirth;
    map['dayOfBirth'] = _dayOfBirth;
    if (_identifiers != null) {
      map['identifiers'] = _identifiers?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// type : "MOBILE"
/// value : "9657461995"

class Identifiers {
  Identifiers({
      String? type, 
      String? value,}){
    _type = type;
    _value = value;
}

  Identifiers.fromJson(dynamic json) {
    _type = json['type'];
    _value = json['value'];
  }
  String? _type;
  String? _value;
Identifiers copyWith({  String? type,
  String? value,
}) => Identifiers(  type: type ?? _type,
  value: value ?? _value,
);
  String? get type => _type;
  String? get value => _value;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['type'] = _type;
    map['value'] = _value;
    return map;
  }

}

/// line : "C/O Dileep Pathak Flat No.4 Ganadhiraj Apartment Wadala Pathardi Road Indira Nagar Nashik Nashik"
/// district : "NASHIK"
/// state : "MAHARASHTRA"
/// pincode : null

class Address {
  Address({
      String? line, 
      String? district, 
      String? state, 
      dynamic pincode,}){
    _line = line;
    _district = district;
    _state = state;
    _pincode = pincode;
}

  Address.fromJson(dynamic json) {
    _line = json['line'];
    _district = json['district'];
    _state = json['state'];
    _pincode = json['pincode'];
  }
  String? _line;
  String? _district;
  String? _state;
  dynamic _pincode;
Address copyWith({  String? line,
  String? district,
  String? state,
  dynamic pincode,
}) => Address(  line: line ?? _line,
  district: district ?? _district,
  state: state ?? _state,
  pincode: pincode ?? _pincode,
);
  String? get line => _line;
  String? get district => _district;
  String? get state => _state;
  dynamic get pincode => _pincode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['line'] = _line;
    map['district'] = _district;
    map['state'] = _state;
    map['pincode'] = _pincode;
    return map;
  }

}