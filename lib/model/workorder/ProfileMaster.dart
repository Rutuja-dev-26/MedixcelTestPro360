class ProfileModel {
  final int profileId;
  final String profileName;
  late  double profilePrice;
  final int profilePriceType;
  final String profilePriceTypeName;
  final int profileVerificationMode;
  final List<TestModel> profileTests;

  ProfileModel({
    required this.profileId,
    required this.profileName,
    required this.profilePrice,
    required this.profilePriceType,
    required this.profilePriceTypeName,
    required this.profileVerificationMode,
    required this.profileTests,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      profileId: int.parse(json['profile_id'].toString()),
      profileName: json['profile_name'],
      profilePrice: double.parse(json['profile_price'].toString()),
      profilePriceType: int.parse(json['profile_price_type'].toString()),
      profilePriceTypeName: json['profile_price_type_name'],
      profileVerificationMode:
      int.parse(json['profile_verification_mode'].toString()),
      profileTests: (json['profile_tests'] as List)
          .map((e) => TestModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'profile_name': profileName,
      'profile_price': profilePrice,
      'profile_price_type': profilePriceType,
      'profile_price_type_name': profilePriceTypeName,
      'profile_verification_mode': profileVerificationMode,
      'profile_tests': profileTests.map((e) => e.toJson()).toList(),
    };
  }
}

class TestModel {
  final int iTestID;
  final String sTestName;
  late double price;

  TestModel({
    required this.iTestID,
    required this.sTestName,
    required this.price,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(
      iTestID: int.parse(json['iTestID'].toString()),
      sTestName: json['sTestName'],
      price: double.parse(json['price'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iTestID': iTestID,
      'sTestName': sTestName,
      'price': price,
    };
  }
}
