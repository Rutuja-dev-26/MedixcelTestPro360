import 'package:medixcel_test_pro360/model/workorder/ProfileMaster.dart';

import '../../screen/workorder_with_test_profile/workorder_with_test_profile.dart';
import 'ProfileMasterResponce.dart';

/// isprofile : false
/// test_data : {"iServiceID":"273","sServiceName":"Total WBC count ","iServiceTypeID":"4","sServiceType":"Clinical Pathology","iSuperServiceTypeID":"1","bSignatureRequired":"1","bStatus":"1","iRate":"500","iInternalCode":"","sSuperServiceType":"Pathology"}
/// profile_data : {"profile_name":"Complete Body Checkup","profile_id":1,"profile_price":1499.00,"profile_price_type":1,"profile_tests":[{"iTestID":101,"sTestName":"Complete Blood Count (CBC)","price":300.00},{"iTestID":102,"sTestName":"Liver Function Test (LFT)","price":600.00},{"iTestID":103,"sTestName":"Kidney Function Test (KFT)","price":600.00}]}

class TestProfileResponse {
  TestProfileResponse({
    bool? isprofile,
    Test? testData,
    ProfileModel? profileData,
  }) {
    _isprofile = isprofile;
    _testData = testData;
    _profileData = profileData;
  }

  TestProfileResponse.fromJson(dynamic json) {
    _isprofile = json['isprofile'];
    _testData =
    json['test_data'] != null ? Test.fromJson(json['test_data']) : null;
    _profileData = json['profile_data'] != null
        ? ProfileModel.fromJson(json['profile_data'])
        : null;
  }
  bool? _isprofile;
  Test? _testData;
  ProfileModel? _profileData;
  TestProfileResponse copyWith({
    bool? isprofile,
    Test? testData,
    ProfileModel? profileData,
  }) =>
      TestProfileResponse(
        isprofile: isprofile ?? _isprofile,
        testData: testData ?? _testData,
        profileData: profileData ?? _profileData,
      );
  bool? get isprofile => _isprofile;
  Test? get testData => _testData;
  ProfileModel? get profileData => _profileData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['isprofile'] = _isprofile;
    if (_testData != null) {
      map['test_data'] = _testData?.toJson();
    }
    if (_profileData != null) {
      map['profile_data'] = _profileData?.toJson();
    }
    return map;
  }
}
