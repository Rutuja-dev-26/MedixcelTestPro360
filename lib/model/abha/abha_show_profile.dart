// To parse this JSON data, do
//
//     final abhaShowProfile = abhaShowProfileFromJson(jsonString);

import 'dart:convert';

AbhaShowProfile abhaShowProfileFromJson(String str) => AbhaShowProfile.fromJson(json.decode(str));

String abhaShowProfileToJson(AbhaShowProfile data) => json.encode(data.toJson());

class AbhaShowProfile {
  int? draw;
  int? recordsTotal;
  int? recordsFiltered;
  List<Datum>? data;

  AbhaShowProfile({
    this.draw,
    this.recordsTotal,
    this.recordsFiltered,
    this.data,
  });

  factory AbhaShowProfile.fromJson(Map<String, dynamic> json) => AbhaShowProfile(
    draw: json["draw"],
    recordsTotal: json["recordsTotal"],
    recordsFiltered: json["recordsFiltered"],
    data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "draw": draw,
    "recordsTotal": recordsTotal,
    "recordsFiltered": recordsFiltered,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class Datum {
  String? id;
  String? requestId;
  String? healthId;
  String? name;
  String? counterNo;
  String? tokenNo;
  String? request;
  PurplePatient? patient;
  String? clinicId;
  String? hfrId;
  String? hipId;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<PatientElement>? patients;
  int? iIndex;
  MedixcelPatient? medixcelPatient;
  dynamic oSchedule;
  dynamic oAdmission;

  Datum({
    this.id,
    this.requestId,
    this.healthId,
    this.name,
    this.counterNo,
    this.tokenNo,
    this.request,
    this.patient,
    this.clinicId,
    this.hfrId,
    this.hipId,
    this.createdAt,
    this.updatedAt,
    this.patients,
    this.iIndex,
    this.medixcelPatient,
    this.oSchedule,
    this.oAdmission,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    requestId: json["request_id"],
    healthId: json["health_id"],
    name: json["name"],
    counterNo: json["counter_no"],
    tokenNo: json["token_no"],
    request: json["request"],
    patient: json["patient"] == null ? null : PurplePatient.fromJson(json["patient"]),
    clinicId: json["clinic_id"],
    hfrId: json["hfr_id"],
    hipId: json["hip_id"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    patients: json["patients"] == null ? [] : List<PatientElement>.from(json["patients"]!.map((x) => PatientElement.fromJson(x))),
    iIndex: json["iIndex"],
    medixcelPatient: json["medixcel_patient"] == null ? null : MedixcelPatient.fromJson(json["medixcel_patient"]),
    oSchedule: json["oSchedule"],
    oAdmission: json["oAdmission"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "request_id": requestId,
    "health_id": healthId,
    "name": name,
    "counter_no": counterNo,
    "token_no": tokenNo,
    "request": request,
    "patient": patient?.toJson(),
    "clinic_id": clinicId,
    "hfr_id": hfrId,
    "hip_id": hipId,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "patients": patients == null ? [] : List<dynamic>.from(patients!.map((x) => x.toJson())),
    "iIndex": iIndex,
    "medixcel_patient": medixcelPatient?.toJson(),
    "oSchedule": oSchedule,
    "oAdmission": oAdmission,
  };
}

class MedixcelPatient {
  int? iPatientId;
  String? sPatientNo;
  String? sShortPatientNo;
  String? sPatientName;
  String? sPatientfName;
  String? sPatientmName;
  String? sPatientlName;
  String? sAddress;
  String? sCity;
  String? sState;
  String? sCountry;
  String? iPincode;
  String? iPhone;
  String? iMobile;
  String? sEmail;
  String? dDob;
  int? iAge;
  String? sGender;
  String? sBloodGroup;
  String? sOfficeAddress;
  String? sOfficeCity;
  String? sOfficeState;
  String? sOfficeCountry;
  String? iOfficePincode;
  String? iOfficePhone;
  String? iOfficeMobile;
  String? sOfficeEmail;
  String? sEmergencyContactName;
  String? iEmergencyContactNo;
  String? sEmergencyContactRelation;
  String? iPrimaryClinicId;
  String? sImage;
  String? iIsVip;
  String? sVipRemarks;
  String? iMembershipTypeId;
  String? sMembershipType;
  String? iCorporatePlanId;
  String? iCorporateRetailId;
  String? iAddedBy;
  DateTime? dtAddedOn;
  String? iIsFrozen;
  dynamic sLastError;
  int? iAccessLevelPermission;
  String? sPatinetTitle;
  String? sUid;
  String? sMedicalCondition;
  String? sFamilyCode;
  String? iIsChild;
  String? iAgeString;
  int? iAgeDays;
  double? iAgeDecimal;
  int? sPatientReferenceId;
  String? sPatientPrimaryClinicId;
  String? sPatientPrimaryClinicName;
  String? sMrn;
  String? sProfession;
  String? iProfession;
  String? sAgePhase;
  int? iAutoEmailNotification;
  String? sRhesus;
  dynamic iIsExternalPatient;
  String? sJicPatientNo;
  String? sLoyaltyCardNo;
  DateTime? dbDob;

  MedixcelPatient({
    this.iPatientId,
    this.sPatientNo,
    this.sShortPatientNo,
    this.sPatientName,
    this.sPatientfName,
    this.sPatientmName,
    this.sPatientlName,
    this.sAddress,
    this.sCity,
    this.sState,
    this.sCountry,
    this.iPincode,
    this.iPhone,
    this.iMobile,
    this.sEmail,
    this.dDob,
    this.iAge,
    this.sGender,
    this.sBloodGroup,
    this.sOfficeAddress,
    this.sOfficeCity,
    this.sOfficeState,
    this.sOfficeCountry,
    this.iOfficePincode,
    this.iOfficePhone,
    this.iOfficeMobile,
    this.sOfficeEmail,
    this.sEmergencyContactName,
    this.iEmergencyContactNo,
    this.sEmergencyContactRelation,
    this.iPrimaryClinicId,
    this.sImage,
    this.iIsVip,
    this.sVipRemarks,
    this.iMembershipTypeId,
    this.sMembershipType,
    this.iCorporatePlanId,
    this.iCorporateRetailId,
    this.iAddedBy,
    this.dtAddedOn,
    this.iIsFrozen,
    this.sLastError,
    this.iAccessLevelPermission,
    this.sPatinetTitle,
    this.sUid,
    this.sMedicalCondition,
    this.sFamilyCode,
    this.iIsChild,
    this.iAgeString,
    this.iAgeDays,
    this.iAgeDecimal,
    this.sPatientReferenceId,
    this.sPatientPrimaryClinicId,
    this.sPatientPrimaryClinicName,
    this.sMrn,
    this.sProfession,
    this.iProfession,
    this.sAgePhase,
    this.iAutoEmailNotification,
    this.sRhesus,
    this.iIsExternalPatient,
    this.sJicPatientNo,
    this.sLoyaltyCardNo,
    this.dbDob,
  });

  factory MedixcelPatient.fromJson(Map<String, dynamic> json) => MedixcelPatient(
    iPatientId: json["iPatientID"],
    sPatientNo: json["sPatientNo"],
    sShortPatientNo: json["sShortPatientNo"],
    sPatientName: json["sPatientName"],
    sPatientfName: json["sPatientfName"],
    sPatientmName: json["sPatientmName"],
    sPatientlName: json["sPatientlName"],
    sAddress: json["sAddress"],
    sCity: json["sCity"],
    sState: json["sState"],
    sCountry: json["sCountry"],
    iPincode: json["iPincode"],
    iPhone: json["iPhone"],
    iMobile: json["iMobile"],
    sEmail: json["sEmail"],
    dDob: json["dDOB"],
    iAge: json["iAge"],
    sGender: json["sGender"],
    sBloodGroup: json["sBloodGroup"],
    sOfficeAddress: json["sOfficeAddress"],
    sOfficeCity: json["sOfficeCity"],
    sOfficeState: json["sOfficeState"],
    sOfficeCountry: json["sOfficeCountry"],
    iOfficePincode: json["iOfficePincode"],
    iOfficePhone: json["iOfficePhone"],
    iOfficeMobile: json["iOfficeMobile"],
    sOfficeEmail: json["sOfficeEmail"],
    sEmergencyContactName: json["sEmergencyContactName"],
    iEmergencyContactNo: json["iEmergencyContactNo"],
    sEmergencyContactRelation: json["sEmergencyContactRelation"],
    iPrimaryClinicId: json["iPrimaryClinicID"],
    sImage: json["sImage"],
    iIsVip: json["iIsVIP"],
    sVipRemarks: json["sVIPRemarks"],
    iMembershipTypeId: json["iMembershipTypeID"],
    sMembershipType: json["sMembershipType"],
    iCorporatePlanId: json["iCorporatePlanID"],
    iCorporateRetailId: json["iCorporateRetailID"],
    iAddedBy: json["iAddedBy"],
    dtAddedOn: json["dtAddedOn"] == null ? null : DateTime.parse(json["dtAddedOn"]),
    iIsFrozen: json["iIsFrozen"],
    sLastError: json["sLastError"],
    iAccessLevelPermission: json["iAccessLevelPermission"],
    sPatinetTitle: json["sPatinetTitle"],
    sUid: json["sUID"],
    sMedicalCondition: json["sMedicalCondition"],
    sFamilyCode: json["sFamilyCode"],
    iIsChild: json["iIsChild"],
    iAgeString: json["iAgeString"],
    iAgeDays: json["iAgeDays"],
    iAgeDecimal: json["iAgeDecimal"]?.toDouble(),
    sPatientReferenceId: json["sPatientReferenceID"],
    sPatientPrimaryClinicId: json["sPatientPrimaryClinicID"],
    sPatientPrimaryClinicName: json["sPatientPrimaryClinicName"],
    sMrn: json["sMRN"],
    sProfession: json["sProfession"],
    iProfession: json["iProfession"],
    sAgePhase: json["sAgePhase"],
    iAutoEmailNotification: json["iAutoEmailNotification"],
    sRhesus: json["sRhesus"],
    iIsExternalPatient: json["iIsExternalPatient"],
    sJicPatientNo: json["sJICPatientNo"],
    sLoyaltyCardNo: json["sLoyaltyCardNo"],
    dbDob: json["dbDOB"] == null ? null : DateTime.parse(json["dbDOB"]),
  );

  Map<String, dynamic> toJson() => {
    "iPatientID": iPatientId,
    "sPatientNo": sPatientNo,
    "sShortPatientNo": sShortPatientNo,
    "sPatientName": sPatientName,
    "sPatientfName": sPatientfName,
    "sPatientmName": sPatientmName,
    "sPatientlName": sPatientlName,
    "sAddress": sAddress,
    "sCity": sCity,
    "sState": sState,
    "sCountry": sCountry,
    "iPincode": iPincode,
    "iPhone": iPhone,
    "iMobile": iMobile,
    "sEmail": sEmail,
    "dDOB": dDob,
    "iAge": iAge,
    "sGender": sGender,
    "sBloodGroup": sBloodGroup,
    "sOfficeAddress": sOfficeAddress,
    "sOfficeCity": sOfficeCity,
    "sOfficeState": sOfficeState,
    "sOfficeCountry": sOfficeCountry,
    "iOfficePincode": iOfficePincode,
    "iOfficePhone": iOfficePhone,
    "iOfficeMobile": iOfficeMobile,
    "sOfficeEmail": sOfficeEmail,
    "sEmergencyContactName": sEmergencyContactName,
    "iEmergencyContactNo": iEmergencyContactNo,
    "sEmergencyContactRelation": sEmergencyContactRelation,
    "iPrimaryClinicID": iPrimaryClinicId,
    "sImage": sImage,
    "iIsVIP": iIsVip,
    "sVIPRemarks": sVipRemarks,
    "iMembershipTypeID": iMembershipTypeId,
    "sMembershipType": sMembershipType,
    "iCorporatePlanID": iCorporatePlanId,
    "iCorporateRetailID": iCorporateRetailId,
    "iAddedBy": iAddedBy,
    "dtAddedOn": dtAddedOn?.toIso8601String(),
    "iIsFrozen": iIsFrozen,
    "sLastError": sLastError,
    "iAccessLevelPermission": iAccessLevelPermission,
    "sPatinetTitle": sPatinetTitle,
    "sUID": sUid,
    "sMedicalCondition": sMedicalCondition,
    "sFamilyCode": sFamilyCode,
    "iIsChild": iIsChild,
    "iAgeString": iAgeString,
    "iAgeDays": iAgeDays,
    "iAgeDecimal": iAgeDecimal,
    "sPatientReferenceID": sPatientReferenceId,
    "sPatientPrimaryClinicID": sPatientPrimaryClinicId,
    "sPatientPrimaryClinicName": sPatientPrimaryClinicName,
    "sMRN": sMrn,
    "sProfession": sProfession,
    "iProfession": iProfession,
    "sAgePhase": sAgePhase,
    "iAutoEmailNotification": iAutoEmailNotification,
    "sRhesus": sRhesus,
    "iIsExternalPatient": iIsExternalPatient,
    "sJICPatientNo": sJicPatientNo,
    "sLoyaltyCardNo": sLoyaltyCardNo,
    "dbDOB": "${dbDob!.year.toString().padLeft(4, '0')}-${dbDob!.month.toString().padLeft(2, '0')}-${dbDob!.day.toString().padLeft(2, '0')}",
  };
}

class PurplePatient {
  String? healthId;
  String? healthIdNumber;
  String? name;
  String? gender;
  Address? address;
  int? yearOfBirth;
  int? monthOfBirth;
  int? dayOfBirth;
  List<Identifier>? identifiers;

  PurplePatient({
    this.healthId,
    this.healthIdNumber,
    this.name,
    this.gender,
    this.address,
    this.yearOfBirth,
    this.monthOfBirth,
    this.dayOfBirth,
    this.identifiers,
  });

  factory PurplePatient.fromJson(Map<String, dynamic> json) => PurplePatient(
    healthId: json["healthId"],
    healthIdNumber: json["healthIdNumber"],
    name: json["name"],
    gender: json["gender"],
    address: json["address"] == null ? null : Address.fromJson(json["address"]),
    yearOfBirth: json["yearOfBirth"],
    monthOfBirth: json["monthOfBirth"],
    dayOfBirth: json["dayOfBirth"],
    identifiers: json["identifiers"] == null ? [] : List<Identifier>.from(json["identifiers"]!.map((x) => Identifier.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "healthId": healthId,
    "healthIdNumber": healthIdNumber,
    "name": name,
    "gender": gender,
    "address": address?.toJson(),
    "yearOfBirth": yearOfBirth,
    "monthOfBirth": monthOfBirth,
    "dayOfBirth": dayOfBirth,
    "identifiers": identifiers == null ? [] : List<dynamic>.from(identifiers!.map((x) => x.toJson())),
  };
}

class Address {
  String? line;
  String? district;
  String? state;
  dynamic pincode;

  Address({
    this.line,
    this.district,
    this.state,
    this.pincode,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    line: json["line"],
    district: json["district"],
    state: json["state"],
    pincode: json["pincode"],
  );

  Map<String, dynamic> toJson() => {
    "line": line,
    "district": district,
    "state": state,
    "pincode": pincode,
  };
}

class Identifier {
  String? type;
  String? value;

  Identifier({
    this.type,
    this.value,
  });

  factory Identifier.fromJson(Map<String, dynamic> json) => Identifier(
    type: json["type"],
    value: json["value"],
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "value": value,
  };
}

class PatientElement {
  int? id;
  String? requestId;
  String? entityType;
  int? entityId;
  String? healthId;
  int? isPrimary;
  String? status;
  DateTime? linkedOn;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic deletedAt;
  String? hipId;
  int? addedBy;
  dynamic profileShareId;
  String? accessToken;
  int? clientId;

  PatientElement({
    this.id,
    this.requestId,
    this.entityType,
    this.entityId,
    this.healthId,
    this.isPrimary,
    this.status,
    this.linkedOn,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.hipId,
    this.addedBy,
    this.profileShareId,
    this.accessToken,
    this.clientId,
  });

  factory PatientElement.fromJson(Map<String, dynamic> json) => PatientElement(
    id: json["id"],
    requestId: json["request_id"],
    entityType: json["entity_type"],
    entityId: json["entity_id"],
    healthId: json["health_id"],
    isPrimary: json["is_primary"],
    status: json["status"],
    linkedOn: json["linked_on"] == null ? null : DateTime.parse(json["linked_on"]),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    deletedAt: json["deleted_at"],
    hipId: json["hip_id"],
    addedBy: json["added_by"],
    profileShareId: json["profile_share_id"],
    accessToken: json["access_token"],
    clientId: json["client_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "request_id": requestId,
    "entity_type": entityType,
    "entity_id": entityId,
    "health_id": healthId,
    "is_primary": isPrimary,
    "status": status,
    "linked_on": linkedOn?.toIso8601String(),
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "deleted_at": deletedAt,
    "hip_id": hipId,
    "added_by": addedBy,
    "profile_share_id": profileShareId,
    "access_token": accessToken,
    "client_id": clientId,
  };
}
