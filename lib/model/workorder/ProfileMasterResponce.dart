import 'package:medixcel_test_pro360/model/workorder/ProfileMaster.dart';

/// data : [{"profile_name":"SIngle verification profile","profile_id":"1","profile_price":"4000","profile_price_type":"1","profile_price_type_name":"Department wise verification","profile_verification_mode":"3","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"275","sTestName":"Differential leukocyte count","price":0},{"iTestID":"277","sTestName":"Absolute eosinophil count (AEC)","price":2000},{"iTestID":"278","sTestName":"Malaria (Slide test) ","price":1000}]},{"profile_name":"Combo Profile deparment wise","profile_id":"2","profile_price":"3000","profile_price_type":"1","profile_price_type_name":"Department wise verification","profile_verification_mode":"1","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"275","sTestName":"Differential leukocyte count","price":0},{"iTestID":"291","sTestName":"Blood Sugar Fasting & PP","price":0},{"iTestID":"293","sTestName":"Serum Creatinine","price":150},{"iTestID":"344","sTestName":"Beta HCG","price":0}]},{"profile_name":"Kidney Profile","profile_id":"3","profile_price":"5920","profile_price_type":"2","profile_price_type_name":"Test wise verification","profile_verification_mode":"2","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"291","sTestName":"Blood Sugar Fasting & PP","price":0},{"iTestID":"282","sTestName":"COMPLETE BLOOD COUNT (CBC)","price":700},{"iTestID":"278","sTestName":"Malaria (Slide test) ","price":1000}]},{"profile_name":"Liver Profile","profile_id":"4","profile_price":"5920","profile_price_type":"2","profile_price_type_name":"Test wise verification","profile_verification_mode":"1","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"326","sTestName":"Urine culture (Aerobic)","price":0},{"iTestID":"358","sTestName":"Widal Test ","price":0},{"iTestID":"348","sTestName":"Urine Routine examination","price":0},{"iTestID":"275","sTestName":"Differential leukocyte count","price":0},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"282","sTestName":"COMPLETE BLOOD COUNT (CBC)","price":700}]},{"profile_name":"Department wise verification","profile_id":"5","profile_price":"2310","profile_price_type":"2","profile_price_type_name":"Test wise verification","profile_verification_mode":"1","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"282","sTestName":"COMPLETE BLOOD COUNT (CBC)","price":700},{"iTestID":"278","sTestName":"Malaria (Slide test) ","price":1000},{"iTestID":"326","sTestName":"Urine culture (Aerobic)","price":0}]},{"profile_name":"perfect single profile","profile_id":"6","profile_price":"1310","profile_price_type":"2","profile_price_type_name":"Test wise verification","profile_verification_mode":"3","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"291","sTestName":"Blood Sugar Fasting & PP","price":0},{"iTestID":"282","sTestName":"COMPLETE BLOOD COUNT (CBC)","price":700}]},{"profile_name":"perfect test profile","profile_id":"7","profile_price":"2500","profile_price_type":"1","profile_price_type_name":"Department wise verification","profile_verification_mode":"2","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"278","sTestName":"Malaria (Slide test) ","price":1000},{"iTestID":"348","sTestName":"Urine Routine examination","price":0},{"iTestID":"291","sTestName":"Blood Sugar Fasting & PP","price":0}]},{"profile_name":"Basic Health Profile","profile_id":"8","profile_price":"4310","profile_price_type":"2","profile_price_type_name":"Test wise verification","profile_verification_mode":"1","profile_tests":[{"iTestID":"273","sTestName":"Total WBC count ","price":500},{"iTestID":"274","sTestName":"Hemoglobin (Hb%)","price":110},{"iTestID":"276","sTestName":"Bleeding time (BT) & Clotting Time (CT)","price":0},{"iTestID":"278","sTestName":"Malaria (Slide test) ","price":1000},{"iTestID":"282","sTestName":"COMPLETE BLOOD COUNT (CBC)","price":700},{"iTestID":"279","sTestName":"ESR (Westergen method)","price":0},{"iTestID":"277","sTestName":"Absolute eosinophil count (AEC)","price":2000}]}]
/// recordsTotal : 8

class ProfileMasterResponce {
  ProfileMasterResponce({
    List<ProfileModel>? data,
    num? recordsTotal,
  }) {
    _data = data;
    _recordsTotal = recordsTotal;
  }

  ProfileMasterResponce.fromJson(dynamic json) {
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(ProfileModel.fromJson(v));
      });
    }
    _recordsTotal = json['recordsTotal'];
  }
  List<ProfileModel>? _data;
  num? _recordsTotal;
  ProfileMasterResponce copyWith({
    List<ProfileModel>? data,
    num? recordsTotal,
  }) =>
      ProfileMasterResponce(
        data: data ?? _data,
        recordsTotal: recordsTotal ?? _recordsTotal,
      );
  List<ProfileModel>? get data => _data;
  num? get recordsTotal => _recordsTotal;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['recordsTotal'] = _recordsTotal;
    return map;
  }
}
